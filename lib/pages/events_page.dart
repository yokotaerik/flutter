import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/event_service.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _description = '';
  List<Event> _events = [];
  final EventService _eventService = EventService();
  bool _loading = true;

  String? _debugMessage;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    setState(() { _debugMessage = 'Iniciando init...'; });
    try {
      await _eventService.init();
      setState(() { _debugMessage = 'init OK, carregando eventos...'; });
      final events = await _eventService.loadEvents();
      setState(() {
        _events = events;
        _loading = false;
        _debugMessage = 'Eventos carregados: ${events.length}';
      });
    } catch (e) {
      setState(() {
        _events = [];
        _loading = false;
        _debugMessage = 'Erro: ' + e.toString();
      });
    }
  }

  Future<void> _saveEvents() async {
    await _eventService.saveEvents(_events);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _addEvent() async {
    if (_formKey.currentState!.validate() && _selectedDate != null && _selectedTime != null) {
      _formKey.currentState!.save();
      final dateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
      final event = Event(dateTime: dateTime, description: _description);
      setState(() {
        _events.add(event);
      });
      await _saveEvents();
      setState(() {
        _selectedDate = null;
        _selectedTime = null;
        _description = '';
      });
      _formKey.currentState!.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Eventos')),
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
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  if (_debugMessage != null) ...[
                    Text(_debugMessage!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 8),
                  ],
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _pickDate,
                                child: Text(_selectedDate == null
                                    ? 'Selecionar Data'
                                    : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _pickTime,
                                child: Text(_selectedTime == null
                                    ? 'Selecionar Hora'
                                    : _selectedTime!.format(context)),
                              ),
                            ),
                          ],
                        ),
                        TextFormField(
                          decoration: const InputDecoration(labelText: 'Descrição'),
                          validator: (value) => value == null || value.isEmpty ? 'Informe a descrição' : null,
                          onSaved: (value) => _description = value ?? '',
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: _addEvent,
                          child: const Text('Registrar Evento'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _events.isEmpty
                        ? const Text('Nenhum evento registrado.')
                        : ListView.builder(
                            itemCount: _events.length,
                            itemBuilder: (context, index) {
                              final e = _events[index];
                              return ListTile(
                                title: Text(e.description),
                                subtitle: Text(
                                  '${e.dateTime.day}/${e.dateTime.month}/${e.dateTime.year} - ${e.dateTime.hour.toString().padLeft(2, '0')}:${e.dateTime.minute.toString().padLeft(2, '0')}',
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
