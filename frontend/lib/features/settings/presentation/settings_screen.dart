import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = <String, List<String>>{
      'Organization': ['Organization profile', 'Branches'],
      'General': ['Language, currency and timezone', 'Localization'],
      'People and access': ['Users', 'Roles and permissions'],
      'Module configuration': [
        'Sales configuration',
        'Inventory configuration',
        'Accounting configuration',
      ],
      'System': ['Audit log', 'Backups'],
    };

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Organization Settings',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        const Text(
          'Configure how this organization uses the ERP. Additional settings will appear as modules are developed.',
        ),
        const SizedBox(height: 20),
        for (final section in sections.entries)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.key,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  for (final item in section.value)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(item),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$item will be implemented later.'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
