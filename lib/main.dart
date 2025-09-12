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
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 4,
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        dividerTheme: const DividerThemeData(thickness: 1.2),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 4,
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        cardTheme: CardThemeData(
          color: Colors.grey[900],
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        dividerTheme: const DividerThemeData(thickness: 1.2),
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Atividade 1'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Utilitários', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _HomeButton(
                  icon: Icons.event,
                  label: 'Registro de Eventos',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EventsPage())),
                ),
                _HomeButton(
                  icon: Icons.lock,
                  label: 'Gerenciador de Senhas',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PasswordManagerPage())),
                ),
                _HomeButton(
                  icon: Icons.shopping_cart,
                  label: 'Lista de Compras',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ShoppingItensPage())),
                ),
                _HomeButton(
                  icon: Icons.book,
                  label: 'Diário Pessoal',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DiaryPage())),
                ),
                const Divider(height: 32),
                Text('Gestão', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _HomeButton(
                  icon: Icons.folder,
                  label: 'Gerenciador de Projetos',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProjectManagerPage())),
                ),
                _HomeButton(
                  icon: Icons.check_circle,
                  label: 'Lista de Tarefas',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TaskListPage())),
                ),
                _HomeButton(
                  icon: Icons.movie,
                  label: 'Catálogo de Filmes',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MovieCatalogPage())),
                ),
                _HomeButton(
                  icon: Icons.menu_book,
                  label: 'Leitor de E-books',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EbookCatalogPage())),
                ),
                _HomeButton(
                  icon: Icons.inventory,
                  label: 'Gerenciador de Inventário',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const InventoryPage())),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _HomeButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 26),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(label, style: const TextStyle(fontSize: 16)),
        ),
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
        onPressed: onTap,
      ),
    );
  }
}

