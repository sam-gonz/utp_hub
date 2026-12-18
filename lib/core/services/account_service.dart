import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:utp_platform/utp_platform.dart';

import 'resilient_http.dart';

class ConnectionException implements Exception {
  final String message;
  final bool requiresSignIn;
  final bool retryable;
  const ConnectionException(
    this.message, {
    this.requiresSignIn = false,
    this.retryable = false,
  });
  @override
  String toString() => message;
}

abstract class CredentialStore {
  Future<String?> read(String key);
  Future<void> write(String key, String? value);
  Future<bool> compareAndWrite(String key, String expected, String value);
}

class SecureCredentialStore implements CredentialStore {
  @override
  Future<bool> compareAndWrite(String key, String expected, String value) =>
      UtpPlatform.compareAndWrite(key, expected, value);
  @override
  Future<String?> read(String key) async {
    try {
      return await UtpPlatform.read(key);
    } on MissingPluginException {
      // Preview platforms do not persist credentials. Android uses the Keystore.
      return null;
    }
  }

  @override
  Future<void> write(String key, String? value) async {
    try {
      await UtpPlatform.write(key, value);
    } on MissingPluginException {
      throw const ConnectionException(
        'La conexión segura de cuentas está disponible en Android.',
      );
    }
  }
}

class DeviceLogin {
  final String deviceCode;
  final String userCode;
  final Uri verificationUri;
  final DateTime expiresAt;
  final int interval;
  final String tenant;
  DeviceLogin(Map<String, dynamic> data, {this.tenant = 'organizations'})
    : deviceCode = data['device_code'] as String,
      userCode = data['user_code'] as String,
      verificationUri = Uri.parse(data['verification_uri'] as String),
      expiresAt = DateTime.now().add(
        Duration(seconds: data['expires_in'] as int),
      ),
      interval = (data['interval'] as int?) ?? 5;
}

class AccountService {
  static final instance = AccountService();
  static const moodleBaseUrl = 'https://virtual.utp.ac.pa/moodle';
  static const scopes =
      'offline_access User.Read EduAssignments.ReadBasic EduRoster.ReadBasic '
      'Team.ReadBasic.All Channel.ReadBasic.All ChannelMessage.Read.All';
  final http.Client client;
  final CredentialStore store;
  late final ResilientHttp requests = ResilientHttp(client);
  Future<String?>? _refreshing;
  AccountService({http.Client? client, CredentialStore? store})
    : client = client ?? http.Client(),
      store = store ?? SecureCredentialStore();

  Future<String?> get moodleToken => store.read('moodle_token');
  Future<String?> get teamsClientId => store.read('teams_client_id');
  Future<String?> get teamsTenant => store.read('teams_tenant');

  Future<void> connectMoodle(
    String token, {
    Future<void> Function()? beforeSave,
  }) async {
    if (token.trim().isEmpty) {
      throw const ConnectionException('Introduce el token de Moodle.');
    }
    final response = await requests.post(
      Uri.parse('$moodleBaseUrl/webservice/rest/server.php'),
      {
        'wstoken': token.trim(),
        'wsfunction': 'core_webservice_get_site_info',
        'moodlewsrestformat': 'json',
      },
    );
    final data = _json(response);
    if (response.statusCode != 200 ||
        data['exception'] != null ||
        data['userid'] == null) {
      throw const ConnectionException(
        'Moodle rechazó el token o no tiene habilitados los servicios web.',
      );
    }
    await beforeSave?.call();
    await store.write('moodle_token', token.trim());
  }

  Future<DeviceLogin> beginTeamsLogin(
    String clientId, {
    String tenant = 'organizations',
  }) async {
    if (!RegExp(r'^[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$')
        .hasMatch(clientId.trim())) {
      throw const ConnectionException(
        'Introduce el Application (client) ID de Microsoft Entra.',
      );
    }
    if (tenant != 'organizations' &&
        !RegExp(r'^[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$')
            .hasMatch(tenant)) {
      throw const ConnectionException(
        'Introduce el Directory (tenant) ID de UTP, o usa organizations para aplicaciones de varios directorios.',
      );
    }
    final response = await requests.post(
      _authUri('devicecode', tenant: tenant),
      {'client_id': clientId.trim(), 'scope': scopes},
    );
    final data = _json(response);
    if (response.statusCode != 200 || data['device_code'] == null) {
      throw const ConnectionException(
        'Microsoft no pudo iniciar sesión. Comprueba el client ID y habilita los flujos de cliente público en Entra.',
      );
    }
    return DeviceLogin(data, tenant: tenant);
  }

  Future<void> completeTeamsLogin(
    String clientId,
    DeviceLogin login, {
    bool Function()? cancelled,
    Future<void> Function()? beforeSave,
  }) async {
    var interval = login.interval;
    while (DateTime.now().isBefore(login.expiresAt)) {
      await Future<void>.delayed(Duration(seconds: interval));
      if (cancelled?.call() == true) {
        throw const ConnectionException('Inicio de sesión cancelado.');
      }
      final response = await requests.post(
        _authUri('token', tenant: login.tenant),
        {
          'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
          'client_id': clientId.trim(),
          'device_code': login.deviceCode,
        },
      );
      final data = _json(response);
      if (cancelled?.call() == true) {
        throw const ConnectionException('Inicio de sesión cancelado.');
      }
      if (response.statusCode == 200 && data['access_token'] != null) {
        await beforeSave?.call();
        await store.write('teams_tenant', login.tenant);
        await _saveTeamsSession(clientId.trim(), data, tenant: login.tenant);
        return;
      }
      switch (data['error']) {
        case 'authorization_pending':
          continue;
        case 'slow_down':
          interval += 5;
          continue;
        case 'authorization_declined':
          throw const ConnectionException('El acceso a Teams fue rechazado.');
        default:
          throw const ConnectionException(
            'Microsoft rechazó el acceso. Puede requerir autorización del administrador de UTP.',
          );
      }
    }
    throw const ConnectionException(
      'El código de Microsoft expiró. Inicia sesión de nuevo.',
    );
  }

  Future<void> _saveTeamsSession(
    String clientId,
    Map<String, dynamic> data, {
    required String tenant,
    String? expectedSession,
  }) async {
    final old = expectedSession == null
        ? <String, dynamic>{}
        : jsonDecode(expectedSession) as Map<String, dynamic>;
    final value = jsonEncode({
      'client_id': clientId,
      'tenant': tenant,
      'access_token': data['access_token'],
      'refresh_token': data['refresh_token'] ?? old['refresh_token'],
      'expires_at': DateTime.now()
          .add(Duration(seconds: (data['expires_in'] as int?) ?? 3600))
          .toIso8601String(),
    });
    if (expectedSession != null) {
      if (!await store.compareAndWrite(
        'teams_session',
        expectedSession,
        value,
      )) {
        throw const ConnectionException(
          'La cuenta de Teams cambió durante la consulta. Se consultará de nuevo.',
        );
      }
    } else {
      await store.write('teams_client_id', clientId);
      await store.write('teams_session', value);
    }
  }

  Future<String?> teamsAccessToken({String? rejectedToken}) {
    return _refreshing ??= _getTeamsToken(rejectedToken: rejectedToken)
        .whenComplete(() => _refreshing = null);
  }

  Future<String?> _getTeamsToken({String? rejectedToken}) async {
    final raw = await store.read('teams_session');
    if (raw == null) return null;
    final session = jsonDecode(raw) as Map<String, dynamic>;
    final expiry = DateTime.tryParse(session['expires_at'] as String? ?? '');
    if (expiry != null &&
        session['access_token'] != rejectedToken &&
        expiry.isAfter(DateTime.now().add(const Duration(minutes: 2)))) {
      return session['access_token'] as String?;
    }
    final clientId = session['client_id'] as String? ?? await teamsClientId;
    if (clientId == null || session['refresh_token'] == null) {
      throw const ConnectionException(
        'La sesión de Teams expiró. Vuelve a conectar tu cuenta.',
        requiresSignIn: true,
      );
    }
    final tenant =
        session['tenant'] as String? ?? await teamsTenant ?? 'organizations';
    final response = await requests.post(_authUri('token', tenant: tenant), {
      'client_id': clientId,
      'grant_type': 'refresh_token',
      'refresh_token': session['refresh_token'] as String,
      'scope': scopes,
    });
    if (response.statusCode == 408 ||
        response.statusCode == 429 ||
        response.statusCode >= 500) {
      throw const ConnectionException(
        'Microsoft no está disponible para renovar la sesión. La cuenta sigue guardada; se reintentará automáticamente.',
        retryable: true,
      );
    }
    final data = _json(response);
    if (response.statusCode != 200 || data['access_token'] == null) {
      final signIn = {
        'invalid_grant',
        'interaction_required',
        'login_required',
        'consent_required',
      }.contains(data['error']);
      throw ConnectionException(
        signIn
            ? 'Microsoft requiere que vuelvas a iniciar sesión en Teams. La última consulta sigue disponible.'
            : 'Microsoft no pudo renovar la sesión. Revisa la configuración de la aplicación y sus permisos.',
        requiresSignIn: signIn,
      );
    }
    await _saveTeamsSession(
      clientId,
      data,
      tenant: tenant,
      expectedSession: raw,
    );
    return data['access_token'] as String;
  }

  Future<void> disconnect(String platform) async {
    if (platform == 'Moodle') {
      await store.write('moodle_token', null);
    } else {
      await store.write('teams_session', null);
    }
  }

  static Uri _authUri(String path, {String tenant = 'organizations'}) =>
      Uri.parse('https://login.microsoftonline.com/$tenant/oauth2/v2.0/$path');
  static Map<String, dynamic> _json(http.Response response) {
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const ConnectionException(
        'El servidor devolvió una respuesta inválida.',
      );
    }
  }
}
