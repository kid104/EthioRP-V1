import 'package:material_ui/material_ui.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ModuleScreen(
        title: 'Inventory',
        description:
            'Stock overview, warehouses, receipts, deliveries and stock adjustments will be implemented here.',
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
