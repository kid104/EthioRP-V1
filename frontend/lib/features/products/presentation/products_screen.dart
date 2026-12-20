import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/product.dart';
import 'viewmodels/product_viewmodel.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});
  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _search = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Product> _filtered(List<Product> products) {
    final q = _search.text.trim().toLowerCase();
    return products.where((p) {
      final matches =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          (p.categoryName ?? '').toLowerCase().contains(q);
      final type = _filter == 'Goods'
          ? !p.isService
          : _filter == 'Services'
          ? p.isService
          : true;
      final status = _filter == 'Active'
          ? p.active
          : _filter == 'Archived'
          ? !p.active
          : true;
      return matches && type && status;
    }).toList();
  }

  Future<void> _openForm({Product? product}) async {
    final state = ref.read(productViewModelProvider);
    if (state.units.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Units of measure are not available.')),
      );
      return;
    }
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: product?.name ?? '');
    final sku = TextEditingController(text: product?.sku ?? '');
    final barcode = TextEditingController(text: product?.barcode ?? '');
    final description = TextEditingController(text: product?.description ?? '');
    final cost = TextEditingController(
      text: product?.costPrice.toString() ?? '0',
    );
    final selling = TextEditingController(
      text: product?.sellingPrice.toString() ?? '0',
    );
    String type = product?.productType ?? 'GOODS';
    int? categoryId = product?.categoryId;
    int unitId = product?.unitId ?? state.units.first.id;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product == null ? 'Create product' : 'Edit product'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _field(name, 'Product name', required: true),
                    _field(sku, 'SKU / Internal reference', required: true),
                    _field(barcode, 'Barcode'),
                    _field(description, 'Description', maxLines: 2),
                    SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(
                        labelText: 'Product type',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'GOODS', child: Text('Goods')),
                        DropdownMenuItem(
                          value: 'SERVICE',
                          child: Text('Service'),
                        ),
                      ],
                      onChanged: (v) =>
                          setDialogState(() => type = v ?? 'GOODS'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int?>(
                      initialValue: categoryId,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('No category'),
                        ),
                        ...state.categories.map(
                          (c) => DropdownMenuItem<int?>(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        ),
                      ],
                      onChanged: (v) => setDialogState(() => categoryId = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: unitId,
                      decoration: const InputDecoration(
                        labelText: 'Unit of measure',
                      ),
                      items: state.units
                          .map(
                            (u) => DropdownMenuItem(
                              value: u.id,
                              child: Text('${u.name} (${u.abbreviation})'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setDialogState(() => unitId = v ?? unitId),
                    ),
                    _field(cost, 'Cost price', numeric: true),
                    _field(selling, 'Selling price', numeric: true),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final data = {
                  'name': name.text.trim(),
                  'sku': sku.text.trim(),
                  'barcode': barcode.text.trim().isEmpty
                      ? null
                      : barcode.text.trim(),
                  'description': description.text.trim(),
                  'productType': type,
                  'categoryId': categoryId,
                  'unitId': unitId,
                  'costPrice': double.parse(cost.text),
                  'sellingPrice': double.parse(selling.text),
                  'imageUrl': null,
                };
                try {
                  await ref
                      .read(productViewModelProvider.notifier)
                      .save(data, id: product?.id);
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (mounted)
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          product == null
                              ? 'Product created.'
                              : 'Product updated.',
                        ),
                      ),
                    );
                } catch (e) {
                  if (mounted)
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          e.toString().replaceFirst('Exception: ', ''),
                        ),
                      ),
                    );
                }
              },
              child: Text(product == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));

    name.dispose();
    sku.dispose();
    barcode.dispose();
    description.dispose();
    cost.dispose();
    selling.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool numeric = false,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      validator: (v) {
        if (required && (v == null || v.trim().isEmpty))
          return '$label is required';
        if (numeric &&
            (double.tryParse(v ?? '') == null || double.parse(v!) < 0))
          return 'Enter a valid non-negative amount';
        return null;
      },
      decoration: InputDecoration(labelText: label),
    ),
  );

  void _details(Product p) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(p.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _detail('SKU', p.sku),
          _detail('Barcode', p.barcode ?? '—'),
          _detail('Category', p.categoryName ?? '—'),
          _detail('Type', p.isService ? 'Service' : 'Goods'),
          _detail('Unit', '${p.unitName} (${p.unitAbbreviation})'),
          _detail('Cost price', '${p.costPrice.toStringAsFixed(2)} ETB'),
          _detail('Selling price', '${p.sellingPrice.toStringAsFixed(2)} ETB'),
          _detail('Status', p.active ? 'Active' : 'Archived'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            _openForm(product: p);
          },
          child: const Text('Edit'),
        ),
      ],
    ),
  );

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        SizedBox(width: 115, child: Text(label)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productViewModelProvider);
    final products = _filtered(state.products);
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: () => ref.read(productViewModelProvider.notifier).load(),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Products',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Manage your products, services, prices and categories.',
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: state.isLoading ? null : () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('New Product'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              _stat(
                'Total products',
                '${state.products.length}',
                Icons.inventory_2,
              ),
              _stat(
                'Active products',
                '${state.products.where((p) => p.active).length}',
                Icons.check_circle_outline,
              ),
              _stat(
                'Archived',
                '${state.products.where((p) => !p.active).length}',
                Icons.archive_outlined,
              ),
            ],
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search by name, SKU or category',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Goods', 'Services', 'Active', 'Archived']
                  .map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
          if (state.error != null)
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(child: Text(state.error!)),
                    TextButton(
                      onPressed: () =>
                          ref.read(productViewModelProvider.notifier).load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          if (state.isLoading && state.products.isEmpty)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (!state.isLoading || state.products.isNotEmpty)
            Card(
              clipBehavior: Clip.antiAlias,
              child: products.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(36),
                      child: Center(child: Text('No products found.')),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 28,
                        columns: const [
                          DataColumn(label: Text('Product')),
                          DataColumn(label: Text('SKU')),
                          DataColumn(label: Text('Category')),
                          DataColumn(label: Text('Type')),
                          DataColumn(label: Text('Unit')),
                          DataColumn(label: Text('Cost price')),
                          DataColumn(label: Text('Selling price')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: products
                            .map(
                              (p) => DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      p.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    onTap: () => _details(p),
                                  ),
                                  DataCell(Text(p.sku)),
                                  DataCell(Text(p.categoryName ?? '—')),
                                  DataCell(
                                    Text(p.isService ? 'Service' : 'Goods'),
                                  ),
                                  DataCell(Text(p.unitAbbreviation)),
                                  DataCell(
                                    Text(
                                      '${p.costPrice.toStringAsFixed(2)} ETB',
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      '${p.sellingPrice.toStringAsFixed(2)} ETB',
                                    ),
                                  ),
                                  DataCell(
                                    Chip(
                                      label: Text(
                                        p.active ? 'Active' : 'Archived',
                                      ),
                                      side: BorderSide.none,
                                    ),
                                  ),
                                  DataCell(
                                    PopupMenuButton<String>(
                                      onSelected: (v) async {
                                        if (v == 'details') _details(p);
                                        if (v == 'edit') _openForm(product: p);
                                        if (v == 'status') {
                                          try {
                                            await ref
                                                .read(
                                                  productViewModelProvider
                                                      .notifier,
                                                )
                                                .toggleActive(p);
                                          } catch (e) {
                                            if (context.mounted)
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(e.toString()),
                                                ),
                                              );
                                          }
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        const PopupMenuItem(
                                          value: 'details',
                                          child: Text('View details'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Edit'),
                                        ),
                                        PopupMenuItem(
                                          value: 'status',
                                          child: Text(
                                            p.active ? 'Archive' : 'Activate',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
            ),
          const SizedBox(height: 10),
          Text(
            'Showing ${products.length} of ${state.products.length} products',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _stat(String title, String value, IconData icon) => SizedBox(
    width: 190,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, size: 27),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
