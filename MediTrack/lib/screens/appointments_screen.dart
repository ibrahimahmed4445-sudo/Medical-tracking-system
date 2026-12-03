import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../store.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final cutoff = DateTime.now().subtract(const Duration(hours: 1));
        final upcoming = store.appointments
            .where((a) => !a.done && a.dateTime.isAfter(cutoff))
            .toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
        final past = store.appointments
            .where((a) => a.done || !a.dateTime.isAfter(cutoff))
            .toList()
          ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Appointments'),
              bottom: TabBar(tabs: [
                Tab(text: 'Upcoming (${upcoming.length})'),
                Tab(text: 'Past (${past.length})'),
              ]),
            ),
            body: TabBarView(children: [
              _AppointmentList(
                  items: upcoming,
                  empty: 'No upcoming appointments.\nTap "Book" to add one.'),
              _AppointmentList(items: past, empty: 'No past appointments yet.'),
            ]),
            floatingActionButton: FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Book'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddAppointmentScreen()),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AppointmentList extends StatelessWidget {
  final List<Appointment> items;
  final String empty;
  const _AppointmentList({required this.items, required this.empty});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(empty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final a = items[i];
        final when =
            '${DateFormat('EEE, d MMM yyyy').format(a.dateTime)} at ${TimeOfDay.fromDateTime(a.dateTime).format(context)}';
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              child: Icon(a.done ? Icons.check : Icons.local_hospital),
            ),
            title: Text(a.doctor),
            subtitle: Text(
                '${a.specialty}\n$when${a.notes.isEmpty ? '' : '\n${a.notes}'}'),
            isThreeLine: true,
            trailing: PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'done') store.toggleAppointmentDone(a.id);
                if (v == 'delete') store.deleteAppointment(a.id);
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                    value: 'done',
                    child: Text(a.done ? 'Mark as not done' : 'Mark as done')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({super.key});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  Doctor? _doctor;
  DateTime? _date;
  TimeOfDay? _time;
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (t != null) setState(() => _time = t);
  }

  void _msg(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _save() {
    if (_doctor == null) return _msg('Please choose a doctor.');
    if (_date == null) return _msg('Please choose a date.');
    if (_time == null) return _msg('Please choose a time.');
    final dt = DateTime(
        _date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
    if (!dt.isAfter(DateTime.now())) return _msg('Please pick a future time.');
    if (store.hasConflict(dt)) {
      return _msg('You already have an appointment at that time.');
    }
    store.addAppointment(Appointment(
      id: newId(),
      doctor: _doctor!.name,
      specialty: _doctor!.specialty,
      dateTime: dt,
      notes: _notes.text.trim(),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book appointment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Choose a doctor',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in doctors)
                ChoiceChip(
                  label: Text('${d.name} · ${d.specialty}'),
                  selected: _doctor == d,
                  onSelected: (_) => setState(() => _doctor = d),
                ),
            ],
          ),
          const SizedBox(height: 20),
          ListTile(
            shape: RoundedRectangleBorder(
                side: BorderSide(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.calendar_today),
            title: Text(_date == null
                ? 'Select date'
                : DateFormat('EEEE, d MMMM yyyy').format(_date!)),
            onTap: _pickDate,
          ),
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(
                side: BorderSide(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.access_time),
            title: Text(_time == null ? 'Select time' : _time!.format(context)),
            onTap: _pickTime,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'Symptoms, questions for the doctor...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text('Confirm booking'),
          ),
        ],
      ),
    );
  }
}
