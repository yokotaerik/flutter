import 'package:flutter/material.dart';
import 'pages/events_page.dart';
import 'pages/shopping_list_page.dart';
import 'pages/diary_page.dart';
import 'pages/password_manager_page.dart';
import 'pages/project_manager_page.dart';
import 'pages/task_list_page.dart';
import 'pages/movie_catalog_page.dart';
import 'pages/ebook_reader_page.dart';
import 'pages/inventory_page.dart';

void main() {
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atividade 1',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(),
    );
  }
}
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atividade 1')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const EventsPage()),
                  );
                },
                child: const Text('Registro de Eventos'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PasswordManagerPage()),
                  );
                },
                child: const Text('Gerenciador de Senhas'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ShoppingItensPage()),
                  );
                },
                child: const Text('Lista de Compras'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DiaryPage()),
                  );
                },
                child: const Text('Diário Pessoal'),
              ),
              const Divider(),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProjectManagerPage()),
                  );
                },
                child: const Text('Gerenciador de Projetos'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TaskListPage()),
                  );
                },
                child: const Text('Lista de Tarefas'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MovieCatalogPage()),
                  );
                },
                child: const Text('Catálogo de Filmes'),
              ),
              ElevatedButton(
                onPressed: () {
                  // Exemplo de uso do EbookReaderPage
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EbookReaderPage(
                        ebookId: 'ebook1',
                        totalPages: 3,
                        pages: const [
                          'Página 1: Bem-vindo ao e-book!',
                          'Página 2: Conteúdo do e-book.',
                          'Página 3: Fim do e-book.',
                        ],
                      ),
                    ),
                  );
                },
                child: const Text('Leitor de E-books'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const InventoryPage()),
                  );
                },
                child: const Text('Gerenciador de Inventário'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

