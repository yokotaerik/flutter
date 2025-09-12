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
        _debugMessage = 'Erro: $e';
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
      appBar: AppBar(
        title: const Text(
          'Registro de Eventos',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.orange,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_formKey.currentState!.validate() && _selectedDate != null && _selectedTime != null) {
            _addEvent();
          }
        },
        icon: const Icon(Icons.event),
        label: const Text('Registrar Evento'),
        backgroundColor: Colors.orange,
      ),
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
          : Container(
              color: Colors.grey[100],
              child: Padding(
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
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: _pickDate,
                                  child: Text(_selectedDate == null
                                      ? 'Selecionar Data'
                                      : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: _pickTime,
                                  child: Text(_selectedTime == null
                                      ? 'Selecionar Hora'
                                      : _selectedTime!.format(context)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Descrição',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty ? 'Informe a descrição' : null,
                            onSaved: (value) => _description = value ?? '',
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _addEvent,
                            child: const Text('Registrar Evento'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: _events.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhum evento registrado.',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _events.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final e = _events[index];
                                return Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.orange,
                                      child: const Icon(Icons.event, color: Colors.white),
                                    ),
                                    title: Text(
                                      e.description,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        '${e.dateTime.day}/${e.dateTime.month}/${e.dateTime.year} - ${e.dateTime.hour.toString().padLeft(2, '0')}:${e.dateTime.minute.toString().padLeft(2, '0')}',
                                        style: const TextStyle(fontSize: 15),
                                      ),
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
