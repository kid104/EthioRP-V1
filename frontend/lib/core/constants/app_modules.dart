import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ModuleDestination {
  const ModuleDestination({
    required this.label,
    required this.route,
  });

  final String label;
  final String route;
}

class AppModule {
  const AppModule({
    required this.id,
    required this.name,
    required this.description,
    required this.route,
    required this.icon,
    required this.color,
    this.destinations = const [],
  });

  final String id;
  final String name;
  final String description;
  final String route;
  final IconData icon;
  final Color color;
  final List<ModuleDestination> destinations;
}

const availableModules = <AppModule>[
  AppModule(
    id: 'dashboard',
    name: 'Dashboard',
    description: 'Business overview and key information',
    route: '/dashboard',
    icon: Icons.dashboard_outlined,
    color: Color(0xFF75649A),
    destinations: [
      ModuleDestination(label: 'Overview', route: '/dashboard'),
    ],
  ),
  AppModule(
    id: 'products',
    name: 'Products',
    description: 'Products, services and categories',
    route: '/products',
    icon: Icons.inventory_2_outlined,
    color: Color(0xFF547A9D),
    destinations: [
      ModuleDestination(label: 'Products', route: '/products'),
    ],
  ),
  AppModule(
    id: 'inventory',
    name: 'Inventory',
    description: 'Stock, warehouses and stock operations',
    route: '/inventory',
    icon: Icons.warehouse_outlined,
    color: Color(0xFF39877D),
    destinations: [
      ModuleDestination(label: 'Overview', route: '/inventory'),
      ModuleDestination(label: 'Operations', route: '/inventory'),
      ModuleDestination(label: 'Reporting', route: '/inventory'),
    ],
  ),
  AppModule(
    id: 'sales',
    name: 'Sales',
    description: 'Quotations, orders and customer sales',
    route: '/sales',
    icon: Icons.point_of_sale_outlined,
    color: Color(0xFFB17B47),
    destinations: [
      ModuleDestination(label: 'Overview', route: '/sales'),
      ModuleDestination(label: 'Orders', route: '/sales'),
    ],
  ),
  AppModule(
    id: 'purchases',
    name: 'Purchases',
    description: 'Purchase orders and supplier transactions',
    route: '/purchases',
    icon: Icons.shopping_bag_outlined,
    color: Color(0xFF647C9E),
    destinations: [
      ModuleDestination(label: 'Overview', route: '/purchases'),
      ModuleDestination(label: 'Orders', route: '/purchases'),
    ],
  ),
  AppModule(
    id: 'contacts',
    name: 'Contacts',
    description: 'Customers and suppliers',
    route: '/contacts',
    icon: Icons.people_outline,
    color: Color(0xFF9274A5),
    destinations: [
      ModuleDestination(label: 'Contacts', route: '/contacts'),
    ],
  ),
  AppModule(
    id: 'accounting',
    name: 'Accounting',
    description: 'Invoices, payments and financial records',
    route: '/accounting',
    icon: Icons.calculate_outlined,
    color: Color(0xFF577C9C),
    destinations: [
      ModuleDestination(label: 'Overview', route: '/accounting'),
    ],
  ),
  AppModule(
    id: 'employees',
    name: 'Employees',
    description: 'Employee information and HR management',
    route: '/employees',
    icon: Icons.badge_outlined,
    color: Color(0xFF9B765E),
    destinations: [
      ModuleDestination(label: 'Employees', route: '/employees'),
    ],
  ),
];

final activeModuleIdsProvider = StateProvider<Set<String>>(
  (ref) => {'dashboard', 'products', 'inventory', 'sales', 'purchases', 'contacts'},
);

final activeModulesProvider = Provider<List<AppModule>>((ref) {
  final activeIds = ref.watch(activeModuleIdsProvider);
  return availableModules.where((module) => activeIds.contains(module.id)).toList();
});

AppModule moduleForLocation(String location) {
  for (final module in availableModules) {
    if (location == module.route || location.startsWith('${module.route}/')) {
      return module;
    }
  }
  return availableModules.first;
}
