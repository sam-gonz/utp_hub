import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/account_service.dart';
import '../../controllers/task_controller.dart';

class AccountsView extends StatefulWidget {
  const AccountsView({super.key});
  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const AccountsView()));
  @override
  State<AccountsView> createState() => _AccountsViewState();
}

class _AccountsViewState extends State<AccountsView> {
  final _moodle = TextEditingController();
  final _clientId = TextEditingController();
  final _tenant = TextEditingController(text: 'organizations');
  bool _busy = false;
  bool _cancelled = false;
  String? _message;
  DeviceLogin? _login;

  @override
  void initState() {
    super.initState();
    _loadClientId();
  }

  Future<void> _loadClientId() async {
    try {
      final id = await AccountService.instance.teamsClientId;
      final tenant = await AccountService.instance.teamsTenant;
      if (mounted) {
        if (id != null) _clientId.text = id;
        if (tenant != null) _tenant.text = tenant;
      }
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'No se pudo leer la configuración segura.');
      }
    }
  }

  @override
  void dispose() {
    _cancelled = true;
    _moodle.dispose();
    _clientId.dispose();
    _tenant.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
      if (mounted) {
        setState(
          () => _message =
              'Consulta terminada. Revisa el estado de cada plataforma.',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _message = e is ConnectionException ? e.message : 'No se pudo conectar. Comprueba tu conexión e inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _login = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cuentas y sincronización')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Conecta tus cuentas para consultar tareas reales. Abrir la app de Teams o Moodle no autoriza a UTP Hub a leer sus datos.',
          ),
          const SizedBox(height: 10),
          const Text(
            'Las cuentas permanecen guardadas al cerrar la app o perder Internet. Teams renueva su sesión automáticamente. Si Microsoft exige volver a iniciar sesión o UTP vence la clave de Moodle, aquí podrás reconectar.',
          ),
          const SizedBox(height: 20),
          Text('Moodle UTP', style: Theme.of(context).textTheme.titleLarge),
          const Text(
            'En Moodle: Preferencias → Claves de seguridad. Usa una clave con acceso a los servicios móviles. Si no aparece, UTP debe habilitar ese servicio.',
          ),
          TextButton(
            onPressed: () => launchUrl(
              Uri.parse('${AccountService.moodleBaseUrl}/user/managetoken.php'),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text('Abrir claves de Moodle UTP'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _moodle,
            enabled: !_busy,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              labelText: 'Token de Moodle',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                    await AccountService.instance.connectMoodle(
                      _moodle.text,
                      beforeSave: () => TaskController.disconnect('Moodle'),
                    );
                    if (mounted) _moodle.clear();
                    await TaskController.sync();
                  }),
            child: const Text('Conectar Moodle'),
          ),
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() => TaskController.disconnect('Moodle')),
            child: const Text('Desconectar Moodle y borrar sus tareas'),
          ),
          const Divider(height: 32),
          Text(
            'Microsoft Teams UTP',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Text(
            'Se necesita una aplicación registrada en Microsoft Entra con flujos de cliente público habilitados. La cuenta UTP y sus permisos pueden requerir autorización del administrador.',
          ),
          TextButton(
            onPressed: () => launchUrl(
              Uri.parse('https://entra.microsoft.com/'),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text('Abrir Microsoft Entra'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _clientId,
            enabled: !_busy,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              labelText: 'Application (client) ID',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _tenant,
            enabled: !_busy,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Directory (tenant) ID, o organizations',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                    final clientId = _clientId.text.trim();
                    final login = await AccountService.instance.beginTeamsLogin(
                      clientId,
                      tenant: _tenant.text.trim(),
                    );
                    if (!mounted) return;
                    setState(() => _login = login);
                    await AccountService.instance.completeTeamsLogin(
                      clientId,
                      login,
                      cancelled: () => _cancelled,
                      beforeSave: () => TaskController.disconnect('Teams'),
                    );
                    await TaskController.sync();
                  }),
            child: const Text('Iniciar sesión con Microsoft'),
          ),
          if (_login != null) ...[
            const SizedBox(height: 12),
            const Text(
              'Abre Microsoft e introduce este código con tu cuenta UTP:',
            ),
            SelectableText(
              _login!.userCode,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => launchUrl(
                    _login!.verificationUri,
                    mode: LaunchMode.externalApplication,
                  ),
                  child: const Text('Abrir Microsoft'),
                ),
                TextButton(
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: _login!.userCode)),
                  child: const Text('Copiar código'),
                ),
              ],
            ),
          ],
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() => TaskController.disconnect('Teams')),
            child: const Text('Desconectar Teams y borrar sus tareas'),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(_message!),
            ),
          const SizedBox(height: 16),
          ValueListenableBuilder<Map<String, String>>(
            valueListenable: TaskController.syncErrors,
            builder: (context, errors, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: errors.entries
                  .map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${entry.key}: ${entry.value}'),
                    ),
                  )
                  .toList(),
            ),
          ),
          const Text(
            'La app consulta al abrirse, al volver a ella y cada minuto mientras está activa. En segundo plano Android programa consultas cada 15 minutos; el sistema puede retrasarlas.',
          ),
        ],
      ),
    );
  }
}
