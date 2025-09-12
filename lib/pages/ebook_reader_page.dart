import 'package:flutter/material.dart';
import '../services/ebook_progress_service.dart';

class EbookReaderPage extends StatefulWidget {
  final String ebookId;
  final int totalPages;
  final List<String> pages; // Conteúdo das páginas
  const EbookReaderPage({super.key, required this.ebookId, required this.totalPages, required this.pages});

  @override
  State<EbookReaderPage> createState() => _EbookReaderPageState();
}

class _EbookReaderPageState extends State<EbookReaderPage> {
  int _currentPage = 0;
  final EbookProgressService _progressService = EbookProgressService();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final saved = await _progressService.loadProgress(widget.ebookId);
    setState(() {
      _currentPage = saved != null && saved < widget.totalPages ? saved : 0;
      _loading = false;
    });
  }

  Future<void> _saveProgress() async {
    await _progressService.saveProgress(widget.ebookId, _currentPage);
  }

  @override
  void dispose() {
    _saveProgress();
    super.dispose();
  }

  void _goToPage(int page) {
    if (page >= 0 && page < widget.totalPages) {
      setState(() {
        _currentPage = page;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      appBar: AppBar(title: Text('E-book')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Text(
                widget.pages[_currentPage],
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.justify,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _currentPage > 0 ? () => _goToPage(_currentPage - 1) : null,
                ),
                Text('Página ${_currentPage + 1} de ${widget.totalPages}'),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _currentPage < widget.totalPages - 1 ? () => _goToPage(_currentPage + 1) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
