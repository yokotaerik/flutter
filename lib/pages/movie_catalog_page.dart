import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

class MovieCatalogPage extends StatefulWidget {
  const MovieCatalogPage({super.key});

  @override
  State<MovieCatalogPage> createState() => _MovieCatalogPageState();
}

class _MovieCatalogPageState extends State<MovieCatalogPage> {
  void _editMovie(Movie movie) async {
    final result = await showDialog<Movie>(
      context: context,
      builder: (context) => _MovieEntryDialog(movie: movie),
    );
    if (result != null) {
      await _service.update(result);
      await _loadMovies();
    }
  }

  void _removeMovie(Movie movie) async {
    await _service.delete(movie.id!);
    await _loadMovies();
  }
  final MovieService _service = MovieService();
  List<Movie> _movies = [];
  bool _loading = true;
  String _search = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    setState(() { _loading = true; });
    final movies = await _service.getAll(query: _search);
    setState(() {
      _movies = movies;
      _loading = false;
    });
  }

  void _addMovie() async {
    final result = await showDialog<Movie>(
      context: context,
      builder: (context) => const _MovieEntryDialog(),
    );
    if (result != null) {
      await _service.insert(result);
      await _loadMovies();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Catálogo de Filmes',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.blue,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMovie,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar Filme'),
        backgroundColor: Colors.blue,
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
                            controller: _searchController,
                            decoration: InputDecoration(
                              labelText: 'Buscar por título ou diretor',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() => _search = value);
                              _loadMovies();
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _search = '');
                            _loadMovies();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: _movies.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhum filme cadastrado.',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _movies.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final movie = _movies[index];
                                return Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.blue,
                                      child: const Icon(Icons.movie, color: Colors.white),
                                    ),
                                    title: Text(
                                      movie.title,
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
                                          Text('Diretor: ${movie.director}'),
                                          const SizedBox(height: 4),
                                          Text('Ano: ${movie.year}'),
                                        ],
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.blue),
                                          tooltip: 'Editar',
                                          onPressed: () => _editMovie(movie),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                                          tooltip: 'Remover',
                                          onPressed: () => _removeMovie(movie),
                                        ),
                                      ],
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

class _MovieEntryDialog extends StatefulWidget {
  final Movie? movie;
  const _MovieEntryDialog({this.movie});

  @override
  State<_MovieEntryDialog> createState() => _MovieEntryDialogState();
}

class _MovieEntryDialogState extends State<_MovieEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _directorController;
  late TextEditingController _yearController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.movie?.title ?? '');
    _directorController = TextEditingController(text: widget.movie?.director ?? '');
    _yearController = TextEditingController(text: widget.movie?.year != null ? widget.movie!.year.toString() : '');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.movie == null ? 'Novo Filme' : 'Editar Filme'),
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
              controller: _directorController,
              decoration: const InputDecoration(labelText: 'Diretor'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe o diretor' : null,
            ),
            TextFormField(
              controller: _yearController,
              decoration: const InputDecoration(labelText: 'Ano'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Informe o ano';
                final year = int.tryParse(value);
                if (year == null || year < 1800 || year > DateTime.now().year + 1) return 'Ano inválido';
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
              final movie = Movie(
                id: widget.movie?.id,
                title: _titleController.text.trim(),
                director: _directorController.text.trim(),
                year: int.parse(_yearController.text.trim()),
              );
              Navigator.of(context).pop(movie);
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
