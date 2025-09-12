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
      appBar: AppBar(title: const Text('Catálogo de E-books')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(labelText: 'Filtrar por título'),
                          onChanged: (value) => setState(() => _filter = value),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _addEbook,
                        tooltip: 'Adicionar E-book',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ebooks.isEmpty
                        ? const Text('Nenhum e-book cadastrado.')
                        : ListView.builder(
                            itemCount: ebooks.length,
                            itemBuilder: (context, index) {
                              final ebook = ebooks[index];
                              final page = (_progress[ebook.id] ?? 0) + 1;
                              return ListTile(
                                title: Text(ebook.title),
                                subtitle: Text('Página atual: $page de ${ebook.totalPages}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      tooltip: 'Editar página',
                                      onPressed: () => _editProgress(ebook),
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
