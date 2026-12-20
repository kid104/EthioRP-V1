import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});
  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final Dio _dio = ApiClient.dio;
  final TextEditingController _search = TextEditingController();
  List<Map<String, dynamic>> _contacts = [];
  bool _loading = true;
  String _type = 'All';
  String _status = 'Active';
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _dio.get(
        '/contacts',
        queryParameters: {
          if (_search.text.trim().isNotEmpty) 'search': _search.text.trim(),
          if (_type != 'All') 'type': _type.toUpperCase(),
          'active': _status == 'Active',
        },
      );
      final data = (response.data as List).cast<Map<String, dynamic>>();
      if (mounted)
        setState(() {
          _contacts = data;
          _loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = _message(e);
          _loading = false;
        });
    }
  }

  String _message(Object e) => e is DioException
      ? (e.response?.data is Map
            ? (e.response!.data['message']?.toString() ??
                  e.message ??
                  'Request failed')
            : e.message ?? 'Request failed')
      : e.toString();

  Future<void> _openForm({Map<String, dynamic>? contact}) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: contact?['name'] ?? '');
    final company = TextEditingController(text: contact?['companyName'] ?? '');
    final email = TextEditingController(text: contact?['email'] ?? '');
    final phone = TextEditingController(text: contact?['phone'] ?? '');
    final tax = TextEditingController(text: contact?['taxNumber'] ?? '');
    final address = TextEditingController(text: contact?['address'] ?? '');
    final city = TextEditingController(text: contact?['city'] ?? '');
    final notes = TextEditingController(text: contact?['notes'] ?? '');
    String type = contact?['contactType'] ?? 'CUSTOMER';
    bool saving = false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: Text(contact == null ? 'New contact' : 'Edit contact'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: type,
                      decoration: const InputDecoration(
                        labelText: 'Contact type',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'CUSTOMER',
                          child: Text('Customer'),
                        ),
                        DropdownMenuItem(
                          value: 'SUPPLIER',
                          child: Text('Supplier'),
                        ),
                        DropdownMenuItem(
                          value: 'BOTH',
                          child: Text('Customer and supplier'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialog(() => type = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    _input(name, 'Contact name', required: true),
                    _input(company, 'Company name'),
                    _input(
                      email,
                      'Email',
                      keyboard: TextInputType.emailAddress,
                    ),
                    _input(phone, 'Phone', keyboard: TextInputType.phone),
                    _input(tax, 'TIN / Tax number'),
                    _input(address, 'Address', maxLines: 2),
                    _input(city, 'City'),
                    _input(notes, 'Notes', maxLines: 3),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialog(() => saving = true);
                      final body = {
                        'name': name.text.trim(),
                        'contactType': type,
                        'companyName': company.text.trim(),
                        'email': email.text.trim(),
                        'phone': phone.text.trim(),
                        'taxNumber': tax.text.trim(),
                        'address': address.text.trim(),
                        'city': city.text.trim(),
                        'notes': notes.text.trim(),
                      };
                      try {
                        if (contact == null) {
                          await _dio.post('/contacts', data: body);
                        } else {
                          await _dio.put(
                            '/contacts/${contact['id']}',
                            data: body,
                          );
                        }
                        if (dialogContext.mounted)
                          Navigator.pop(dialogContext, true);
                      } catch (e) {
                        setDialog(() => saving = false);
                        if (dialogContext.mounted)
                          ScaffoldMessenger.of(
                            dialogContext,
                          ).showSnackBar(SnackBar(content: Text(_message(e))));
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
    for (final c in [name, company, email, phone, tax, address, city, notes]) {
      c.dispose();
    }
    if (result == true) {
      await _load();
    }
  }

  Widget _input(
    TextEditingController c,
    String label, {
    bool required = false,
    TextInputType? keyboard,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextFormField(
      controller: c,
      keyboardType: keyboard,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: required
          ? (v) =>
                v == null || v.trim().isEmpty ? 'This field is required' : null
          : null,
    ),
  );

  Future<void> _toggle(Map<String, dynamic> contact) async {
    final active = contact['active'] == true;
    try {
      await _dio.patch(
        '/contacts/${contact['id']}/${active ? 'archive' : 'activate'}',
      );
      await _load();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_message(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final customers = _contacts
        .where(
          (c) => c['contactType'] == 'CUSTOMER' || c['contactType'] == 'BOTH',
        )
        .length;
    final suppliers = _contacts
        .where(
          (c) => c['contactType'] == 'SUPPLIER' || c['contactType'] == 'BOTH',
        )
        .length;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contacts',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  const Text('Manage customers and suppliers in one place.'),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('New contact'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _stat(
              'Contacts',
              _contacts.length.toString(),
              Icons.people_outline,
            ),
            _stat('Customers', customers.toString(), Icons.person_outline),
            _stat(
              'Suppliers',
              suppliers.toString(),
              Icons.local_shipping_outlined,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 280,
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Search name, email, phone...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _search.clear();
                      _load();
                    },
                    icon: const Icon(Icons.clear),
                  ),
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _load(),
              ),
            ),
            SizedBox(
              width: 160,
              child: DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),
                items: const ['All', 'Customer', 'Supplier', 'Both']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                  _load();
                },
              ),
            ),
            SizedBox(
              width: 150,
              child: DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const ['Active', 'Archived']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                  _load();
                },
              ),
            ),
            IconButton(
              tooltip: 'Refresh',
              onPressed: _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(_error!),
                  const SizedBox(height: 8),
                  OutlinedButton(onPressed: _load, child: const Text('Retry')),
                ],
              ),
            ),
          )
        else if (_contacts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: Text('No contacts found. Create your first contact.'),
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: _contacts
                  .map(
                    (c) => ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          c['contactType'] == 'SUPPLIER'
                              ? Icons.local_shipping_outlined
                              : Icons.person_outline,
                        ),
                      ),
                      title: Text(c['name'] ?? ''),
                      subtitle: Text(
                        [
                              c['companyName'],
                              c['email'],
                              c['phone'],
                              c['contactType'],
                            ]
                            .where((v) => v != null && v.toString().isNotEmpty)
                            .join(' • '),
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') _openForm(contact: c);
                          if (v == 'toggle') _toggle(c);
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                          PopupMenuItem(
                            value: 'toggle',
                            child: Text(
                              c['active'] == true ? 'Archive' : 'Activate',
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget _stat(String label, String value, IconData icon) => SizedBox(
    width: 190,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: Theme.of(context).textTheme.titleLarge),
                Text(label),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
