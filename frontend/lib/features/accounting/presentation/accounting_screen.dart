import 'package:material_ui/material_ui.dart';

class AccountingScreen extends StatelessWidget {
  const AccountingScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ModuleScreen(
        title: 'Accounting',
        description:
            'Invoices, payments and financial records will be implemented here.',
      );
}

class _ModuleScreen extends StatelessWidget {
  const _ModuleScreen({required this.title, required this.description});
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(description),
        ],
      );
}
