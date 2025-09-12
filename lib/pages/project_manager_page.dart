import 'package:flutter/material.dart';
import '../models/project.dart';
import '../services/project_service.dart';

class ProjectManagerPage extends StatefulWidget {
  const ProjectManagerPage({super.key});

  @override
  State<ProjectManagerPage> createState() => _ProjectManagerPageState();
}

class _ProjectManagerPageState extends State<ProjectManagerPage> {
  void _removeProject(Project project) async {
    await _service.delete(project.id!);
    await _loadProjects();
  }
  final ProjectService _service = ProjectService();
  List<Project> _projects = [];
  String? _selectedStatus;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() { _loading = true; });
    final projects = await _service.getAll(status: _selectedStatus);
    setState(() {
      _projects = projects;
      _loading = false;
    });
  }

  void _addProject() async {
    final result = await showDialog<Project>(
      context: context,
      builder: (context) => const _ProjectEntryDialog(),
    );
    if (result != null) {
      await _service.insert(result);
      await _loadProjects();
    }
  }

  void _editProject(Project project) async {
    final result = await showDialog<Project>(
      context: context,
      builder: (context) => _ProjectEntryDialog(project: project),
    );
    if (result != null) {
      await _service.update(result);
      await _loadProjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gerenciador de Projetos',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.indigo,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProject,
        icon: const Icon(Icons.add),
        label: const Text('Novo Projeto'),
        backgroundColor: Colors.indigo,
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
                        const Text(
                          'Filtrar por status:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: _selectedStatus,
                          hint: const Text('Todos'),
                          items: [null, 'Em andamento', 'Concluído']
                              .map((status) => DropdownMenuItem<String>(
                                    value: status,
                                    child: Text(status ?? 'Todos'),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value;
                            });
                            _loadProjects();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: _projects.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhum projeto cadastrado.',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _projects.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final project = _projects[index];
                                return Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    leading: CircleAvatar(
                                      backgroundColor: project.status == 'Concluído'
                                          ? Colors.green
                                          : Colors.indigo,
                                      child: Icon(
                                        project.status == 'Concluído' ? Icons.check : Icons.work,
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: Text(
                                      project.name,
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
                                          Text(
                                            project.description,
                                            style: const TextStyle(fontSize: 15),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Status: ${project.status}',
                                            style: TextStyle(
                                              color: project.status == 'Concluído'
                                                  ? Colors.green
                                                  : Colors.indigo,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.indigo),
                                          tooltip: 'Editar',
                                          onPressed: () => _editProject(project),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                                          tooltip: 'Remover',
                                          onPressed: () => _removeProject(project),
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

class _ProjectEntryDialog extends StatefulWidget {
  final Project? project;
  const _ProjectEntryDialog({this.project});

  @override
  State<_ProjectEntryDialog> createState() => _ProjectEntryDialogState();
}

class _ProjectEntryDialogState extends State<_ProjectEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  String _status = 'Em andamento';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.project?.name ?? '');
    _descriptionController = TextEditingController(text: widget.project?.description ?? '');
    _status = widget.project?.status ?? 'Em andamento';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.project == null ? 'Novo Projeto' : 'Editar Projeto'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe o nome' : null,
            ),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descrição'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Informe a descrição' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: ['Em andamento', 'Concluído']
                  .map((status) => DropdownMenuItem<String>(
                        value: status,
                        child: Text(status),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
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
              final project = Project(
                id: widget.project?.id,
                name: _nameController.text.trim(),
                description: _descriptionController.text.trim(),
                status: _status,
              );
              Navigator.of(context).pop(project);
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
