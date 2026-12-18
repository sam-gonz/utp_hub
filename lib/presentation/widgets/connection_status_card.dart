import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../controllers/task_controller.dart';
import '../views/accounts/accounts_view.dart';

class ConnectionStatusCard extends StatelessWidget {
  const ConnectionStatusCard({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      TaskController.isSyncing,
      TaskController.syncErrors,
      TaskController.platformLastSync,
    ]),
    builder: (context, _) {
      final errors = TaskController.syncErrors.value;
      final times = TaskController.platformLastSync.value;
      final attention = errors.isNotEmpty || times.length < 2;
      return Material(
        color: AppTheme.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          side: BorderSide(color: AppTheme.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 0),
              child: Row(
                children: [
                  Icon(
                    Icons.sync_outlined,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      TaskController.isSyncing.value
                          ? 'Consultando cuentas…'
                          : 'Moodle y Teams',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => AccountsView.open(context),
                    child: Text(attention ? 'Conectar' : 'Gestionar'),
                  ),
                ],
              ),
            ),
            Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                title: Text(
                  attention ? 'Revisa tus conexiones' : 'Últimas consultas',
                  style: TextStyle(
                    fontSize: 12,
                    color: attention
                        ? AppTheme.warningText
                        : AppTheme.textSecondary,
                  ),
                ),
                children: [
                  for (final platform in ['Moodle', 'Teams'])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '$platform: ${errors[platform] ?? (times[platform] == null ? 'Sin consulta confirmada' : 'Consulta exitosa')}'
                          '${times[platform] == null ? '' : '\nÚltima consulta: ${DateFormat('dd/MM HH:mm').format(times[platform]!)}'}',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  for (final entry in errors.entries.where(
                    (e) => e.key != 'Moodle' && e.key != 'Teams',
                  ))
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${entry.key}: ${entry.value}',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
