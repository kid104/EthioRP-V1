import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_modules.dart';

class AppsScreen extends ConsumerWidget {
  const AppsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeIds = ref.watch(activeModuleIdsProvider);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Apps', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        const Text(
          'Activate the modules your organization wants to use. Activated modules appear in the application launcher.',
        ),
        const SizedBox(height: 20),
        for (final module in availableModules.where((m) => m.id != 'dashboard'))
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: module.color,
                    foregroundColor: Colors.white,
                    child: Icon(module.icon),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          module.description,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch.adaptive(
                    value: activeIds.contains(module.id),
                    onChanged: (enabled) {
                      final updated = {...activeIds};
                      if (enabled) {
                        updated.add(module.id);
                      } else {
                        updated.remove(module.id);
                      }
                      ref.read(activeModuleIdsProvider.notifier).state =
                          updated;
                    },
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          'Test mode: activation is stored in local application state and resets when the app restarts.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
