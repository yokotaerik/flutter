import 'package:flutter/material.dart';
import '../services/ebook_progress_service.dart';
import '../models/ebook.dart';

class EbookCatalogPage extends StatefulWidget {
  const EbookCatalogPage({super.key});

  @override
  State<EbookCatalogPage> createState() => _EbookCatalogPageState();
}

class _EbookCatalogPageState extends State<EbookCatalogPage> {
  final List<Ebook> _ebooks = [];
  final Map<String, int> _progress = {};
  String _filter = '';
  final _progressService = EbookProgressService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _loading = true);
    for (final ebook in _ebooks) {
      final page = await _progressService.loadProgress(ebook.id) ?? 0;
      _progress[ebook.id] = page;
    }
    setState(() => _loading = false);
  }

  void _addEbook() async {
    final result = await showDialog<Ebook>(
      context: context,
      builder: (context) => const _EbookEntryDialog(),
    );
    if (result != null) {
      setState(() => _ebooks.add(result));
      await _loadProgress();
    }
  }

  void _editProgress(Ebook ebook) async {
    final controller = TextEditingController(text: ((_progress[ebook.id] ?? 0) + 1).toString());
    final page = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Editar página de "${ebook.title}"'),
        content: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Página'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value != null && value > 0 && value <= ebook.totalPages) {
                Navigator.of(context).pop(value - 1);
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (page != null) {
      await _progressService.saveProgress(ebook.id, page);
      setState(() => _progress[ebook.id] = page);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ebooks = _ebooks.where((e) => e.title.toLowerCase().contains(_filter.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Catálogo de E-books',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.green,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEbook,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar E-book'),
        backgroundColor: Colors.green,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              color: Colors.grey[100],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: 'Filtrar por título',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: (value) => setState(() => _filter = value),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, color: Colors.green),
                          onPressed: _addEbook,
                          tooltip: 'Adicionar E-book',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: ebooks.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhum e-book cadastrado.',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: ebooks.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final ebook = ebooks[index];
                                final page = (_progress[ebook.id] ?? 0) + 1;
                                return Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.green,
                                      child: const Icon(Icons.menu_book, color: Colors.white),
                                    ),
                                    title: Text(
                                      ebook.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text('Página atual: $page de ${ebook.totalPages}'),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.green),
                                      tooltip: 'Editar página',
                                      onPressed: () => _editProgress(ebook),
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

class _EbookEntryDialog extends StatefulWidget {
  const _EbookEntryDialog();

  @override
  State<_EbookEntryDialog> createState() => _EbookEntryDialogState();
}

class _EbookEntryDialogState extends State<_EbookEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _pagesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Novo E-book'),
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
              controller: _pagesController,
              decoration: const InputDecoration(labelText: 'Total de páginas'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Informe o total de páginas';
                final p = int.tryParse(value);
                if (p == null || p < 1) return 'Valor inválido';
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
              final ebook = Ebook(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: _titleController.text.trim(),
                totalPages: int.parse(_pagesController.text.trim()),
              );
              Navigator.of(context).pop(ebook);
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
