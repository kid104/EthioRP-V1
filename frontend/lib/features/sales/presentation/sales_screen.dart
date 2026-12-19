import 'package:material_ui/material_ui.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ModuleScreen(
        title: 'Sales',
        description:
            'Sales quotations, orders and customer transactions will be implemented here.',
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
