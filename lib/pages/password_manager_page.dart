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
      appBar: AppBar(title: const Text('Gerenciador de Senhas')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  if (_debugMessage != null) ...[
                    Text(_debugMessage!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 8),
                  ],
                  ElevatedButton(
                    onPressed: _addEntry,
                    child: const Text('Cadastrar Nova Senha'),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _entries.isEmpty
                        ? const Text('Nenhum serviço cadastrado.')
                        : ListView.builder(
                            itemCount: _entries.length,
                            itemBuilder: (context, index) {
                              final entry = _entries[index];
                              final isVisible = _showPassword[index] ?? false;
                              return ListTile(
                                title: Text(entry.service),
                                subtitle: Column(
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
                                isThreeLine: true,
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
