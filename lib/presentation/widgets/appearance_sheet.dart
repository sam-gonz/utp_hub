import 'package:flutter/material.dart';

import '../controllers/theme_controller.dart';

class AppearanceSheet {
  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: ThemeController.mode,
          builder: (context, selected, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apariencia',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text('Elige cómo quieres ver UTP Hub.'),
              const SizedBox(height: 16),
              for (final option in const [
                (
                  ThemeMode.system,
                  'Automático',
                  'Sigue el tema de tu dispositivo',
                  Icons.brightness_auto_outlined,
                ),
                (
                  ThemeMode.light,
                  'Claro',
                  'Superficies claras y azul pizarra',
                  Icons.light_mode_outlined,
                ),
                (
                  ThemeMode.dark,
                  'Oscuro',
                  'Azul profundo y contraste suave',
                  Icons.dark_mode_outlined,
                ),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Semantics(
                    selected: selected == option.$1,
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      tileColor: selected == option.$1
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      leading: Icon(option.$4),
                      title: Text(option.$2),
                      subtitle: Text(option.$3),
                      trailing: selected == option.$1
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () => ThemeController.setMode(option.$1),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
