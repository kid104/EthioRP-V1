import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_modules.dart';

Future<void> showAppLauncher(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black26,
    builder: (dialogContext) => Consumer(
      builder: (context, ref, child) {
        final modules = ref.watch(activeModulesProvider);
        return Dialog(
          alignment: Alignment.topLeft,
          insetPadding: const EdgeInsets.only(left: 12, top: 68),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 370, maxHeight: 570),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Applications',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: GridView.builder(
                      shrinkWrap: true,
                      itemCount: modules.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.95,
                          ),
                      itemBuilder: (context, index) {
                        final module = modules[index];
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            Navigator.pop(dialogContext);
                            context.go(module.route);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 49,
                                height: 49,
                                decoration: BoxDecoration(
                                  color: module.color,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  module.icon,
                                  color: Colors.white,
                                  size: 25,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                module.name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 22),
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.settings_outlined),
                    title: const Text('Settings'),
                    subtitle: const Text('Organization configuration'),
                    onTap: () {
                      Navigator.pop(dialogContext);
                      context.go('/settings');
                    },
                  ),
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.apps_outlined),
                    title: const Text('Apps'),
                    subtitle: const Text('Browse and activate modules'),
                    onTap: () {
                      Navigator.pop(dialogContext);
                      context.go('/apps');
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
