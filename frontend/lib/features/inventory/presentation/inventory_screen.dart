import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final inventoryApiProvider = Provider<InventoryApi>((ref) => InventoryApi(ApiClient.dio));

class InventoryApi {
  InventoryApi(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> summary() async => _map((await _dio.get('/inventory/summary')).data);
  Future<List<Map<String, dynamic>>> warehouses() async => _list((await _dio.get('/inventory/warehouses')).data);
  Future<List<Map<String, dynamic>>> balances({int? warehouseId, String? search}) async => _list(
    (await _dio.get('/inventory/balances', queryParameters: {
      if (warehouseId != null) 'warehouseId': warehouseId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    })).data,
  );
  Future<List<Map<String, dynamic>>> movements() async => _list((await _dio.get('/inventory/movements')).data);
  Future<List<Map<String, dynamic>>> products() async => _list((await _dio.get('/products', queryParameters: {'type': 'GOODS', 'active': true})).data);
  Future<void> createWarehouse(Map<String, dynamic> body) async => _dio.post('/inventory/warehouses', data: body);
  Future<void> transact(Map<String, dynamic> body) async => _dio.post('/inventory/transactions', data: body);

  static Map<String, dynamic> _map(dynamic value) => Map<String, dynamic>.from(value as Map);
  static List<Map<String, dynamic>> _list(dynamic value) => (value as List)
      .map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});
  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  Map<String, dynamic> _summary = {};
  List<Map<String, dynamic>> _warehouses = [];
  List<Map<String, dynamic>> _balances = [];
  List<Map<String, dynamic>> _movements = [];
  bool _loading = true;
  String? _error;
  int? _warehouseFilter;
  final _search = TextEditingController();

  InventoryApi get _api => ref.read(inventoryApiProvider);

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final values = await Future.wait([
        _api.summary(), _api.warehouses(), _api.balances(warehouseId: _warehouseFilter, search: _search.text), _api.movements(),
      ]);
      if (!mounted) return;
      setState(() {
        _summary = values[0] as Map<String, dynamic>;
        _warehouses = values[1] as List<Map<String, dynamic>>;
        _balances = values[2] as List<Map<String, dynamic>>;
        _movements = values[3] as List<Map<String, dynamic>>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = _errorMessage(e); });
    }
  }

  String _errorMessage(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) return data['message'].toString();
      if (data is Map && data['detail'] != null) return data['detail'].toString();
      return e.response?.statusCode == null ? 'Could not connect to the backend. Check the API URL and server.' : 'Request failed (${e.response?.statusCode}).';
    }
    return e.toString().replaceFirst('Exception: ', '');
  }

  double _number(dynamic value) => value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
  String _qty(dynamic value) => _number(value).toStringAsFixed(3).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ListView(padding: const EdgeInsets.all(32), children: [const Icon(Icons.cloud_off, size: 48), const SizedBox(height: 12), Text(_error!, textAlign: TextAlign.center), const SizedBox(height: 16), Center(child: FilledButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Retry')))])
                : ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Inventory', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text('Monitor stock, warehouses and inventory movements', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))])), IconButton(onPressed: _load, tooltip: 'Refresh', icon: const Icon(Icons.refresh))]),
                      const SizedBox(height: 20),
                      LayoutBuilder(builder: (context, constraints) {
                        final columns = constraints.maxWidth > 850 ? 4 : constraints.maxWidth > 520 ? 2 : 1;
                        final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
                        return Wrap(spacing: 12, runSpacing: 12, children: [
                          _statCard('Tracked products', '${_summary['trackedProducts'] ?? 0}', Icons.inventory_2_outlined, width),
                          _statCard('Low-stock items', '${_summary['lowStockItems'] ?? 0}', Icons.warning_amber_outlined, width),
                          _statCard('Warehouses', '${_summary['warehouses'] ?? _warehouses.length}', Icons.warehouse_outlined, width),
                          _statCard('Units on hand', _qty(_summary['totalUnitsOnHand'] ?? 0), Icons.stacked_bar_chart, width),
                        ]);
                      }),
                      const SizedBox(height: 24),
                      Card(clipBehavior: Clip.antiAlias, child: Column(children: [
                        TabBar(controller: _tabs, isScrollable: true, tabs: const [Tab(text: 'Stock balances'), Tab(text: 'Warehouses'), Tab(text: 'Movements'), Tab(text: 'Actions')]),
                        SizedBox(height: 520, child: TabBarView(controller: _tabs, children: [_balancesTab(), _warehousesTab(), _movementsTab(), _actionsTab()])),
                      ])),
                    ],
                  ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, double width) => SizedBox(width: width, child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: Theme.of(context).colorScheme.primary)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 5), Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))]))]))));

  Widget _balancesTab() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      Wrap(spacing: 12, runSpacing: 8, children: [
        SizedBox(width: 260, child: TextField(
          controller: _search,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search product or SKU', border: OutlineInputBorder(), isDense: true),
          onSubmitted: (_) => _load(),
        )),
        SizedBox(width: 220, child: DropdownButtonFormField<int?>(
          value: _warehouseFilter,
          decoration: const InputDecoration(labelText: 'All warehouses', border: OutlineInputBorder(), isDense: true),
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text('All warehouses')),
            ..._warehouses.map((w) => DropdownMenuItem<int?>(value: (w['id'] as num).toInt(), child: Text('${w['name']}'))),
          ],
          onChanged: (v) { setState(() => _warehouseFilter = v); _load(); },
        )),
      ]),
      const SizedBox(height: 12),
      Expanded(child: _balances.isEmpty
        ? const Center(child: Text('No stock balances found. Record opening stock or receive inventory.'))
        : ListView.separated(
            itemCount: _balances.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final b = _balances[i];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.inventory_2_outlined)),
                title: Text('${b['productName'] ?? 'Product'}', maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${b['sku'] ?? ''} • ${b['warehouseName'] ?? ''}'),
                trailing: Text('${_qty(b['quantity'])} ${b['unitAbbreviation'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700)),
              );
            },
          ),
      ),
    ]),
  );

  Widget _warehousesTab() => Padding(padding: const EdgeInsets.all(16), child: Column(children: [Row(children: [Text('Warehouses', style: Theme.of(context).textTheme.titleMedium), const Spacer(), FilledButton.icon(onPressed: _showWarehouseDialog, icon: const Icon(Icons.add), label: const Text('Add warehouse'))]), const SizedBox(height: 12), Expanded(child: _warehouses.isEmpty ? const Center(child: Text('No warehouses found.')) : ListView.separated(itemCount: _warehouses.length, separatorBuilder: (_, __) => const Divider(), itemBuilder: (_, i) { final w = _warehouses[i]; return ListTile(leading: const CircleAvatar(child: Icon(Icons.warehouse_outlined)), title: Text('${w['name']}'), subtitle: Text('${w['code']} • ${w['address'] ?? 'No address'}'), trailing: Chip(label: Text(w['active'] == true ? 'Active' : 'Inactive'))); }))]));

  Widget _movementsTab() => Padding(padding: const EdgeInsets.all(16), child: _movements.isEmpty ? const Center(child: Text('No stock movements recorded yet.')) : ListView.separated(itemCount: _movements.length, separatorBuilder: (_, __) => const Divider(), itemBuilder: (_, i) { final m = _movements[i]; return ListTile(leading: CircleAvatar(child: Icon(_movementIcon('${m['movementType']}'))), title: Text('${m['productName']} • ${m['movementType']}'), subtitle: Text('${m['warehouseName']}  |  ${_qty(m['quantityBefore'])} → ${_qty(m['quantityAfter'])}\n${m['reason'] ?? ''}'), isThreeLine: true, trailing: Text(_qty(m['quantity']), style: const TextStyle(fontWeight: FontWeight.bold))); }));

  IconData _movementIcon(String type) => switch (type) { 'RECEIPT' => Icons.south_west, 'ISSUE' => Icons.north_east, 'OPENING' => Icons.playlist_add, _ => Icons.tune };

  Widget _actionsTab() => Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text('Inventory operations', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8), const Text('Record stock entering, leaving or being counted in a warehouse.'), const SizedBox(height: 20), _actionButton('Record opening stock', 'OPENING', Icons.playlist_add), _actionButton('Receive stock', 'RECEIPT', Icons.south_west), _actionButton('Issue stock', 'ISSUE', Icons.north_east), _actionButton('Adjust stock count', 'ADJUSTMENT', Icons.tune)]));

  Widget _actionButton(String label, String type, IconData icon) => Padding(padding: const EdgeInsets.only(bottom: 10), child: OutlinedButton.icon(onPressed: () => _showTransactionDialog(type), icon: Icon(icon), label: Padding(padding: const EdgeInsets.symmetric(vertical: 13), child: Text(label))));

  Future<void> _showWarehouseDialog() async {
    final formKey = GlobalKey<FormState>(); final name = TextEditingController(); final code = TextEditingController(); final address = TextEditingController();
    try {
      final saved = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('Add warehouse'), content: Form(key: formKey, child: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [_field(name, 'Warehouse name'), _field(code, 'Code'), _field(address, 'Address', required: false)]))), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')), FilledButton(onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(dialogContext, true); }, child: const Text('Create'))]));
      if (saved == true) { await _api.createWarehouse({'name': name.text.trim(), 'code': code.text.trim(), 'address': address.text.trim().isEmpty ? null : address.text.trim()}); if (mounted) { _notice('Warehouse created'); await _load(); } }
    } catch (e) { if (mounted) _notice(_errorMessage(e), error: true); }
    finally { await Future<void>.delayed(const Duration(milliseconds: 300)); name.dispose(); code.dispose(); address.dispose(); }
  }

  Future<void> _showTransactionDialog(String type) async {
    final formKey = GlobalKey<FormState>();
    final quantity = TextEditingController();
    final reason = TextEditingController();
    final reference = TextEditingController();

    List<Map<String, dynamic>> products = [];
    int? productId;
    int? warehouseId = _warehouses.isEmpty
        ? null
        : (_warehouses.first['id'] as num).toInt();
    bool loadingProducts = true;
    bool loadStarted = false;
    String? productsError;
    bool submitting = false;

    try {
      final saved = await showDialog<bool>(
        context: context,
        barrierDismissible: !submitting,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) {
            // Start loading after the dialog has been inserted into the tree.
            // The dialog therefore appears immediately with an in-dialog loader.
            if (!loadStarted) {
              loadStarted = true;
              Future.microtask(() async {
                try {
                  final result = await _api.products();
                  if (!dialogContext.mounted) return;
                  setDialogState(() {
                    products = result;
                    productId = products.isEmpty
                        ? null
                        : (products.first['id'] as num).toInt();
                    loadingProducts = false;
                    productsError = null;
                  });
                } catch (e) {
                  if (!dialogContext.mounted) return;
                  setDialogState(() {
                    loadingProducts = false;
                    productsError = _errorMessage(e);
                  });
                }
              });
            }

            return AlertDialog(
              title: Text(_transactionTitle(type)),
              content: SizedBox(
                width: 440,
                child: loadingProducts
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Loading products...'),
                          ],
                        ),
                      )
                    : productsError != null
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(productsError!),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () {
                                    setDialogState(() {
                                      loadingProducts = true;
                                      productsError = null;
                                      loadStarted = false;
                                    });
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Retry'),
                                ),
                              ),
                            ],
                          )
                        : Form(
                            key: formKey,
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DropdownButtonFormField<int>(
                                    value: productId,
                                    decoration: const InputDecoration(
                                      labelText: 'Product',
                                    ),
                                    items: products
                                        .map((p) => DropdownMenuItem<int>(
                                              value: (p['id'] as num).toInt(),
                                              child: Text(
                                                '${p['name']} (${p['sku'] ?? ''})',
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ))
                                        .toList(),
                                    onChanged: (v) => setDialogState(
                                      () => productId = v,
                                    ),
                                    validator: (v) => v == null
                                        ? 'Select a product'
                                        : null,
                                  ),
                                  const SizedBox(height: 12),
                                  DropdownButtonFormField<int>(
                                    value: warehouseId,
                                    decoration: const InputDecoration(
                                      labelText: 'Warehouse',
                                    ),
                                    items: _warehouses
                                        .where((w) => w['active'] == true)
                                        .map((w) => DropdownMenuItem<int>(
                                              value: (w['id'] as num).toInt(),
                                              child: Text('${w['name']}'),
                                            ))
                                        .toList(),
                                    onChanged: (v) => setDialogState(
                                      () => warehouseId = v,
                                    ),
                                    validator: (v) => v == null
                                        ? 'Select a warehouse'
                                        : null,
                                  ),
                                  _field(
                                    quantity,
                                    type == 'ADJUSTMENT'
                                        ? 'New physical quantity'
                                        : 'Quantity',
                                    number: true,
                                  ),
                                  _field(reason, 'Reason', required: false),
                                  _field(
                                    reference,
                                    'Reference number',
                                    required: false,
                                  ),
                                  if (type == 'ADJUSTMENT')
                                    const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Enter the new total physical stock count, not the difference.',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  if (products.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 12),
                                      child: Text(
                                        'No active goods products found. Create an active Goods product first.',
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
              ),
              actions: [
                TextButton(
                  onPressed: submitting
                      ? null
                      : () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: loadingProducts ||
                          productsError != null ||
                          products.isEmpty ||
                          submitting
                      ? null
                      : () {
                          if (formKey.currentState!.validate()) {
                            Navigator.pop(dialogContext, true);
                          }
                        },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        ),
      );

      if (saved == true) {
        await _api.transact({
          'productId': productId,
          'warehouseId': warehouseId,
          'movementType': type,
          'quantity': double.parse(quantity.text.trim()),
          'reason': reason.text.trim().isEmpty ? null : reason.text.trim(),
          'referenceNumber': reference.text.trim().isEmpty
              ? null
              : reference.text.trim(),
        });
        if (mounted) {
          _notice('Stock transaction recorded');
          await _load();
          _tabs.animateTo(0);
        }
      }
    } catch (e) {
      if (mounted) _notice(_errorMessage(e), error: true);
    } finally {
      // Allow the dialog's closing transition to finish before disposing fields.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      quantity.dispose();
      reason.dispose();
      reference.dispose();
    }
  }

  String _transactionTitle(String type) => switch (type) { 'OPENING' => 'Opening stock', 'RECEIPT' => 'Receive stock', 'ISSUE' => 'Issue stock', _ => 'Adjust stock' };

  Widget _field(TextEditingController controller, String label, {bool required = true, bool number = false}) => Padding(padding: const EdgeInsets.only(top: 12), child: TextFormField(controller: controller, keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()), validator: (v) { if (required && (v == null || v.trim().isEmpty)) return 'This field is required'; if (number && v != null && (double.tryParse(v) == null || double.parse(v) <= 0)) return 'Enter a number greater than zero'; return null; }));

  void _notice(String message, {bool error = false}) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? Theme.of(context).colorScheme.error : null)); }
}
