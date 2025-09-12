import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  void _removeTask(Task task) async {
    await _service.delete(task.id!);
    await _loadTasks();
  }
  final TaskService _service = TaskService();
  List<Task> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() { _loading = true; });
    final tasks = await _service.getAll();
    setState(() {
      _tasks = tasks;
      _loading = false;
    });
  }

  void _addTask() async {
    final result = await showDialog<Task>(
      context: context,
      builder: (context) => const _TaskEntryDialog(),
    );
    if (result != null) {
      await _service.insert(result);
      await _loadTasks();
    }
  }

  void _editTask(Task task) async {
    final result = await showDialog<Task>(
      context: context,
      builder: (context) => _TaskEntryDialog(task: task),
    );
    if (result != null) {
      await _service.update(result);
      await _loadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lista de Tarefas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTask,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar Tarefa'),
        backgroundColor: Colors.deepPurple,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              color: Colors.grey[100],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Expanded(
                      child: _tasks.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhuma tarefa cadastrada.',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _tasks.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final task = _tasks[index];
                                return Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                    leading: CircleAvatar(
                                      backgroundColor: task.priority == 'Alta'
                                          ? Colors.redAccent
                                          : task.priority == 'Média'
                                              ? Colors.orangeAccent
                                              : Colors.green,
                                      child: Text(
                                        task.title.isNotEmpty ? task.title[0].toUpperCase() : '?',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    title: Text(
                                      task.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        'Prioridade: ${task.priority}',
                                        style: TextStyle(
                                          color: task.priority == 'Alta'
                                              ? Colors.redAccent
                                              : task.priority == 'Média'
                                                  ? Colors.orangeAccent
                                                  : Colors.green,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.deepPurple),
                                          tooltip: 'Editar',
                                          onPressed: () => _editTask(task),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                                          tooltip: 'Remover',
                                          onPressed: () => _removeTask(task),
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

class _TaskEntryDialog extends StatefulWidget {
  final Task? task;
  const _TaskEntryDialog({this.task});

  @override
  State<_TaskEntryDialog> createState() => _TaskEntryDialogState();
}

class _TaskEntryDialogState extends State<_TaskEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  String _priority = 'Alta';

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _priority = widget.task?.priority ?? 'Alta';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? 'Nova Tarefa' : 'Editar Tarefa'),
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
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Prioridade'),
              items: ['Alta', 'Média', 'Baixa']
                  .map((priority) => DropdownMenuItem<String>(
                        value: priority,
                        child: Text(priority),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _priority = value);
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
              final task = Task(
                id: widget.task?.id,
                title: _titleController.text.trim(),
                priority: _priority,
              );
              Navigator.of(context).pop(task);
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
