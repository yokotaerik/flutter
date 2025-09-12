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
      appBar: AppBar(title: const Text('Catálogo de Filmes')),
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
                          controller: _searchController,
                          decoration: const InputDecoration(
                            labelText: 'Buscar por título ou diretor',
                            prefixIcon: Icon(Icons.search),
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
                  ElevatedButton(
                    onPressed: _addMovie,
                    child: const Text('Adicionar Filme'),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _movies.isEmpty
                        ? const Text('Nenhum filme cadastrado.')
                        : ListView.builder(
                            itemCount: _movies.length,
                            itemBuilder: (context, index) {
                              final movie = _movies[index];
                              return ListTile(
                                title: Text(movie.title),
                                subtitle: Text('Diretor: ${movie.director}\nAno: ${movie.year}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      tooltip: 'Editar',
                                      onPressed: () => _editMovie(movie),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      tooltip: 'Remover',
                                      onPressed: () => _removeMovie(movie),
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
