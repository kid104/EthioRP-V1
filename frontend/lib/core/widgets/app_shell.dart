import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_modules.dart';
import 'app_launcher.dart';
import 'profile_menu.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final module = moduleForLocation(location);
    final theme = Theme.of(context);
    final isUtilityPage = location == '/settings' || location == '/apps';

    return Scaffold(
      body: Column(
        children: [
          Material(
            color: const Color(0xFF75649A),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 58,
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Applications',
                      onPressed: () => showAppLauncher(context),
                      icon: const Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Ethiopian ERP',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 22),
                    if (!isUtilityPage)
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: module.destinations.map((destination) {
                              final selected = location == destination.route;
                              return Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: TextButton(
                                  onPressed: () {},
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: selected
                                        ? Colors.white.withValues(alpha: 0.16)
                                        : Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                  ),
                                  child: Text(destination.label),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () => ScaffoldMessenger.of(context)
                          .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Notifications will be added later.',
                              ),
                            ),
                          ),
                      icon: const Icon(
                        Icons.notifications_none,
                        color: Colors.white,
                      ),
                    ),
                    const ProfileMenu(),
                    const SizedBox(width: 10),
                  ],
                ),
              ),
            ),
          ),
          Container(
            height: 48,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: theme.dividerColor.withValues(alpha: 0.16),
                ),
              ),
            ),
            child: Text(
              isUtilityPage
                  ? (location == '/settings' ? 'Settings' : 'Apps')
                  : module.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
