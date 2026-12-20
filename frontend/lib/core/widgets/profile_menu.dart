import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/theme_controller.dart';

final userStatusProvider = StateProvider<String>((ref) => 'Online');

class ProfileMenu extends ConsumerWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(userStatusProvider);
    final themeMode = ref.watch(themeModeProvider);

    return PopupMenuButton<String>(
      tooltip: 'Profile',
      offset: const Offset(0, 48),
      onSelected: (value) {
        if (value.startsWith('status:')) {
          ref.read(userStatusProvider.notifier).state = value.substring(
            'status:'.length,
          );
        } else if (value == 'theme') {
          ref.read(themeModeProvider.notifier).state =
              themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
        } else if (value == 'account' || value == 'preferences') {
          _showInformationDialog(
            context,
            value == 'account' ? 'My Account' : 'My Preferences',
            value == 'account'
                ? 'Account profile details will be connected to authentication later.'
                : 'Theme and personal interface preferences are managed here.',
          );
        } else if (value == 'logout') {
          _showInformationDialog(
            context,
            'Logout',
            'This is a test run. The authentication logout flow has not been connected.',
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Row(
            children: [
              const CircleAvatar(
                radius: 18,
                child: Icon(Icons.person_outline, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Demo User',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 12,
                        color: status == 'Online'
                            ? Colors.green
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'account',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.person_outline),
            title: Text('My Account'),
          ),
        ),
        const PopupMenuItem(
          value: 'preferences',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.tune),
            title: Text('My Preferences'),
          ),
        ),
        PopupMenuItem(
          value: 'status:Online',
          child: const ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.circle, color: Colors.green, size: 13),
            title: Text('Online'),
          ),
        ),
        const PopupMenuItem(
          value: 'status:Away',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.circle, color: Colors.orange, size: 13),
            title: Text('Away'),
          ),
        ),
        const PopupMenuItem(
          value: 'status:Do Not Disturb',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.do_not_disturb_on, color: Colors.red, size: 16),
            title: Text('Do Not Disturb'),
          ),
        ),
        PopupMenuItem(
          value: 'theme',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.dark_mode_outlined),
            title: Text(
              themeMode == ThemeMode.dark
                  ? 'Switch to light mode'
                  : 'Switch to dark mode',
            ),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text('Logout'),
          ),
        ),
      ],
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        child: CircleAvatar(
          radius: 17,
          child: Icon(Icons.person_outline, size: 19),
        ),
      ),
    );
  }
}

void _showInformationDialog(
  BuildContext context,
  String title,
  String message,
) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
