import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../services/inventory_service.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  void _removeItem(InventoryItem item) async {
    await _service.delete(item.id!);
    await _loadItems();
  }
  final InventoryService _service = InventoryService();
  List<InventoryItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() { _loading = true; });
    final items = await _service.getAll();
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  void _addItem() async {
    final result = await showDialog<InventoryItem>(
      context: context,
      builder: (context) => const _InventoryEntryDialog(),
    );
    if (result != null) {
      await _service.insert(result);
      await _loadItems();
    }
  }

  Future<void> _updateQuantity(InventoryItem item, int delta) async {
    final newQuantity = item.quantity + delta;
    if (newQuantity < 0) return;
    final updated = InventoryItem(
      id: item.id,
      name: item.name,
      quantity: newQuantity,
      price: item.price,
    );
    await _service.update(updated);
    await _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventário')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: _addItem,
                    child: const Text('Adicionar Item'),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _items.isEmpty
                        ? const Text('Nenhum item cadastrado.')
                        : ListView.builder(
                            itemCount: _items.length,
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              return ListTile(
                                title: Text(item.name),
                                subtitle: Text('Quantidade: ${item.quantity}\nPreço: R\$ ${item.price.toStringAsFixed(2)}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove),
                                      onPressed: () => _updateQuantity(item, -1),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add),
                                      onPressed: () => _updateQuantity(item, 1),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      tooltip: 'Remover',
                                      onPressed: () => _removeItem(item),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _InventoryEntryDialog extends StatefulWidget {
  const _InventoryEntryDialog();

  @override
  State<_InventoryEntryDialog> createState() => _InventoryEntryDialogState();
}

class _InventoryEntryDialogState extends State<_InventoryEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Novo Item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe o nome' : null,
            ),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Quantidade'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Informe a quantidade';
                final q = int.tryParse(value);
                if (q == null || q < 0) return 'Quantidade inválida';
                return null;
              },
            ),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Preço'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Informe o preço';
                final p = double.tryParse(value.replaceAll(',', '.'));
                if (p == null || p < 0) return 'Preço inválido';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final item = InventoryItem(
                name: _nameController.text.trim(),
                quantity: int.parse(_quantityController.text.trim()),
                price: double.parse(_priceController.text.trim().replaceAll(',', '.')),
              );
              Navigator.of(context).pop(item);
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
