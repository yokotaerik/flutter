
import 'package:flutter/material.dart';
import '../models/shopping_item.dart';
import '../services/shopping_list_service.dart';

class ShoppingItensPage extends StatefulWidget {
  const ShoppingItensPage({super.key});

  @override
  State<ShoppingItensPage> createState() => _ShoppingItensPageState();
}

class _ShoppingItensPageState extends State<ShoppingItensPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  final ShoppingListService _service = ShoppingListService();
  List<ShoppingItem> _itens = [];
  bool _loading = true;
  String? _debugMessage;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    setState(() { _debugMessage = 'Iniciando init...'; });
    try {
      await _service.init();
      setState(() { _debugMessage = 'init OK, carregando itens...'; });
      final itens = await _service.loadItens();
      setState(() {
        _itens = itens;
        _loading = false;
        _debugMessage = 'Itens carregados: ${itens.length}';
      });
    } catch (e) {
      setState(() {
        _itens = [];
        _loading = false;
        _debugMessage = 'Erro: $e';
      });
    }
  }

  Future<void> _saveItens() async {
    await _service.saveItens(_itens);
  }

  void _addItem() async {
    if (_formKey.currentState!.validate()) {
      final name = _controller.text.trim();
      setState(() {
        _itens.add(ShoppingItem(name: name, check: false));
      });
      await _saveItens();
      setState(() {
        _controller.clear();
      });
    }
  }

  void _toggleCheck(int index) async {
    setState(() {
      _itens[index].check = !_itens[index].check;
    });
    await _saveItens();
  }

  void _deleteItem(int index) async {
    setState(() {
      _itens.removeAt(index);
    });
    await _saveItens();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lista de Compras',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.teal,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _addItem();
          }
        },
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Adicionar'),
        backgroundColor: Colors.teal,
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  if (_debugMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(_debugMessage!, style: const TextStyle(color: Colors.red)),
                  ]
                ],
              ),
            )
          : Container(
              color: Colors.grey[100],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    if (_debugMessage != null) ...[
                      Text(_debugMessage!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 8),
                    ],
                    Form(
                      key: _formKey,
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _controller,
                              decoration: InputDecoration(
                                labelText: 'Novo item',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (value) => value == null || value.trim().isEmpty ? 'Informe o nome do item' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _addItem,
                            child: const Text('Adicionar'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: _itens.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhum item na lista.',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _itens.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = _itens[index];
                                return Dismissible(
                                  key: Key(item.name + index.toString()),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    color: Colors.red,
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    child: const Icon(Icons.delete, color: Colors.white),
                                  ),
                                  onDismissed: (_) => _deleteItem(index),
                                  child: Card(
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ListTile(
                                      leading: Checkbox(
                                        value: item.check,
                                        onChanged: (_) => _toggleCheck(index),
                                        activeColor: Colors.teal,
                                      ),
                                      title: Text(
                                        item.name,
                                        style: TextStyle(
                                          decoration: item.check ? TextDecoration.lineThrough : null,
                                          color: item.check ? Colors.grey : Colors.black,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 17,
                                        ),
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                                        onPressed: () => _deleteItem(index),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}