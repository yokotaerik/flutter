import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../services/diary_service.dart';

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  final DiaryService _service = DiaryService();
  List<DiaryEntry> _entries = [];
  List<DiaryEntry> _filteredEntries = [];
  bool _loading = true;
  String? _debugMessage;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initAndLoad();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initAndLoad() async {
    setState(() { _debugMessage = 'Iniciando init...'; });
    try {
      await _service.init();
      setState(() { _debugMessage = 'init OK, carregando entradas...'; });
      final entries = await _service.loadEntries();
      setState(() {
        _entries = entries;
        _filteredEntries = entries;
        _loading = false;
        _debugMessage = 'Entradas carregadas: ${entries.length}';
      });
    } catch (e) {
      setState(() {
        _entries = [];
        _filteredEntries = [];
        _loading = false;
        _debugMessage = 'Erro: $e';
      });
    }
  }

  Future<void> _saveEntries() async {
    await _service.saveEntries(_entries);
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredEntries = List.from(_entries);
      } else {
        _filteredEntries = _entries.where((e) => e.title.toLowerCase().contains(query)).toList();
      }
    });
  }

  void _addEntry() async {
    final result = await showDialog<DiaryEntry>(
      context: context,
      builder: (context) => const _DiaryEntryDialog(),
    );
    if (result != null) {
      setState(() {
        _entries.add(result);
        _onSearchChanged();
      });
      await _saveEntries();
    }
  }

  void _deleteEntry(int index) async {
    setState(() {
      final entry = _filteredEntries[index];
      _entries.remove(entry);
      _filteredEntries.removeAt(index);
    });
    await _saveEntries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Diário Pessoal',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.purple,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEntry,
        icon: const Icon(Icons.add),
        label: const Text('Nova Entrada'),
        backgroundColor: Colors.purple,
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
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              labelText: 'Buscar por título',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _addEntry,
                          child: const Text('Nova Entrada'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: _filteredEntries.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhuma entrada encontrada.',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _filteredEntries.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final entry = _filteredEntries[index];
                                return Dismissible(
                                  key: Key(entry.title + entry.date.toIso8601String()),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    color: Colors.red,
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    child: const Icon(Icons.delete, color: Colors.white),
                                  ),
                                  onDismissed: (_) => _deleteEntry(index),
                                  child: Card(
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                      leading: CircleAvatar(
                                        backgroundColor: Colors.purple,
                                        child: const Icon(Icons.book, color: Colors.white),
                                      ),
                                      title: Text(
                                        entry.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 18,
                                        ),
                                      ),
                                      subtitle: Padding(
                                        padding: const EdgeInsets.only(top: 4.0),
                                        child: Text(
                                          '${entry.date.day}/${entry.date.month}/${entry.date.year}\n${entry.content}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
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

class _DiaryEntryDialog extends StatefulWidget {
  const _DiaryEntryDialog();

  @override
  State<_DiaryEntryDialog> createState() => _DiaryEntryDialogState();
}

class _DiaryEntryDialogState extends State<_DiaryEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova Entrada'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe o título' : null,
            ),
            TextFormField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Conteúdo'),
              minLines: 2,
              maxLines: 5,
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe o conteúdo' : null,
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
              final entry = DiaryEntry(
                title: _titleController.text.trim(),
                content: _contentController.text.trim(),
                date: DateTime.now(),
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
