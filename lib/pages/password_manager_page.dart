import 'package:flutter/material.dart';
import '../models/password_entry.dart';
import '../services/password_service.dart';

class PasswordManagerPage extends StatefulWidget {
  const PasswordManagerPage({super.key});

  @override
  State<PasswordManagerPage> createState() => _PasswordManagerPageState();
}

class _PasswordManagerPageState extends State<PasswordManagerPage> {
  final PasswordService _service = PasswordService();
  List<PasswordEntry> _entries = [];
  bool _loading = true;
  String? _debugMessage;
  final Map<int, bool> _showPassword = {};

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() { _loading = true; });
    try {
      final entries = await _service.getAll();
      setState(() {
        _entries = entries;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _entries = [];
        _loading = false;
        _debugMessage = 'Erro: $e';
      });
    }
  }

  void _addEntry() async {
    final result = await showDialog<PasswordEntry>(
      context: context,
      builder: (context) => const _PasswordEntryDialog(),
    );
    if (result != null) {
      await _service.insert(result);
      await _loadEntries();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gerenciador de Senhas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.pink,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEntry,
        icon: const Icon(Icons.add),
        label: const Text('Nova Senha'),
        backgroundColor: Colors.pink,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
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
                    Expanded(
                      child: _entries.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhum serviço cadastrado.',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _entries.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final entry = _entries[index];
                                final isVisible = _showPassword[index] ?? false;
                                return Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.pink,
                                      child: const Icon(Icons.lock, color: Colors.white),
                                    ),
                                    title: Text(
                                      entry.service,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Usuário: ${entry.username}'),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  isVisible ? 'Senha: ${entry.password}' : 'Senha: ••••••••',
                                                  style: const TextStyle(letterSpacing: 1.5),
                                                ),
                                              ),
                                              IconButton(
                                                icon: Icon(
                                                  isVisible ? Icons.visibility_off : Icons.visibility,
                                                  color: Colors.pink,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    _showPassword[index] = !isVisible;
                                                  });
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    isThreeLine: true,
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

class _PasswordEntryDialog extends StatefulWidget {
  const _PasswordEntryDialog();

  @override
  State<_PasswordEntryDialog> createState() => _PasswordEntryDialogState();
}

class _PasswordEntryDialogState extends State<_PasswordEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _serviceController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova Senha'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _serviceController,
              decoration: const InputDecoration(labelText: 'Serviço'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe o serviço' : null,
            ),
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Usuário'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe o usuário' : null,
            ),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Senha'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe a senha' : null,
              obscureText: true,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final entry = PasswordEntry(
                service: _serviceController.text.trim(),
                username: _usernameController.text.trim(),
                password: _passwordController.text.trim(),
              );
              Navigator.pop(context, entry);
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
