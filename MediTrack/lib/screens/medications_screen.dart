import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';

class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final tt = Theme.of(context).textTheme;
        final doses = store.todayDoses();
        final now = DateTime.now();

        return Scaffold(
          appBar: AppBar(title: const Text('Medicines')),
          body: store.medications.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                        'No medicines yet.\nTap "Add" to set up your daily doses.',
                        textAlign: TextAlign.center),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text("Today's doses", style: tt.titleMedium),
                    ),
                    for (final d in doses)
                      Card(
                        child: CheckboxListTile(
                          value: store.isTaken(d.med.id, d.time, now),
                          onChanged: (_) =>
                              store.toggleTaken(d.med.id, d.time),
                          title: Text('${d.med.name} · ${d.med.dosage}'),
                          subtitle: Text(displayTime(context, d.time)),
                          secondary: const Icon(Icons.medication_outlined),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('All medicines', style: tt.titleMedium),
                    ),
                    for (final m in store.medications)
                      Card(
                        child: ListTile(
                          title: Text(m.name),
                          subtitle: Text(
                              '${m.dosage}\n${m.times.map((t) => displayTime(context, t)).join(', ')}'),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => store.deleteMedication(m.id),
                          ),
                        ),
                      ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Add'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddMedicationScreen()),
            ),
          ),
        );
      },
    );
  }
}

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _name = TextEditingController();
  final _dosage = TextEditingController();
  final List<String> _times = [];

  @override
  void dispose() {
    _name.dispose();
    _dosage.dispose();
    super.dispose();
  }

  void _msg(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _setTimes(List<String> times) => setState(() {
        _times
          ..clear()
          ..addAll(times);
      });

  Future<void> _addTime() async {
    final t = await showTimePicker(
        context: context, initialTime: const TimeOfDay(hour: 8, minute: 0));
    if (t == null) return;
    final s = timeToString(t);
    if (!_times.contains(s)) {
      setState(() {
        _times.add(s);
        _times.sort();
      });
    }
  }

  void _save() {
    if (_name.text.trim().isEmpty) return _msg('Please enter the medicine name.');
    if (_times.isEmpty) return _msg('Please add at least one time.');
    store.addMedication(Medication(
      id: newId(),
      name: _name.text.trim(),
      dosage: _dosage.text.trim().isEmpty ? '1 dose' : _dosage.text.trim(),
      times: List<String>.from(_times),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add medicine')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
                labelText: 'Medicine name', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _dosage,
            decoration: const InputDecoration(
                labelText: 'Dosage',
                hintText: 'e.g. 1 tablet, 500 mg, 5 ml',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          Text('Quick schedules',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                  label: const Text('Once daily'),
                  onPressed: () => _setTimes(['08:00'])),
              ActionChip(
                  label: const Text('Twice daily'),
                  onPressed: () => _setTimes(['08:00', '20:00'])),
              ActionChip(
                  label: const Text('3 times daily'),
                  onPressed: () => _setTimes(['08:00', '14:00', '20:00'])),
            ],
          ),
          const SizedBox(height: 20),
          Text('Times', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _times)
                InputChip(
                  label: Text(displayTime(context, t)),
                  onDeleted: () => setState(() => _times.remove(t)),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: const Text('Add time'),
                onPressed: _addTime,
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text('Save medicine'),
          ),
        ],
      ),
    );
  }
}
