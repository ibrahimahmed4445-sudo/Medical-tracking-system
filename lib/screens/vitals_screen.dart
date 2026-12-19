import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../store.dart';
import '../widgets/line_chart.dart';

// ===========================================================================
// Member 3: Health records (blood pressure, heart rate, weight, glucose)
// ===========================================================================
class VitalsScreen extends StatefulWidget {
  const VitalsScreen({super.key});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  VitalType _type = VitalType.bloodPressure;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final tt = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        final all = store.vitalsOf(_type); // oldest first
        final recent = all.length > 14 ? all.sublist(all.length - 14) : all;
        final latest = all.isEmpty ? null : all.last;
        final isBp = _type == VitalType.bloodPressure;

        return Scaffold(
          appBar: AppBar(title: const Text('Health')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in VitalType.values)
                    ChoiceChip(
                      avatar: Icon(t.icon, size: 18),
                      label: Text(t.label),
                      selected: _type == t,
                      onSelected: (_) => setState(() => _type = t),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Latest ${_type.label.toLowerCase()}',
                          style: tt.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        latest == null
                            ? 'No readings yet'
                            : '${latest.display} ${_type.unit}',
                        style: tt.headlineMedium,
                      ),
                      if (latest != null)
                        Text(DateFormat('d MMM yyyy, HH:mm')
                            .format(latest.dateTime)),
                      const SizedBox(height: 4),
                      Text(_type.reference, style: tt.bodySmall),
                      const SizedBox(height: 16),
                      if (recent.length >= 2) ...[
                        LineChart(
                          values: [for (final v in recent) v.value],
                          values2: isBp
                              ? [for (final v in recent) v.value2 ?? v.value]
                              : null,
                          color: cs.primary,
                          color2: cs.tertiary,
                          decimals: _type == VitalType.weight ? 1 : 0,
                        ),
                        if (isBp)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                                'Upper line: systolic, lower line: diastolic',
                                style: tt.bodySmall),
                          ),
                      ] else
                        const Text('Add at least two readings to see a chart.'),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                child: Text('History', style: tt.titleMedium),
              ),
              if (all.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('Tap "Add reading" to log your first value.'),
                ),
              for (final v in all.reversed)
                Card(
                  child: ListTile(
                    leading: Icon(_type.icon),
                    title: Text('${v.display} ${_type.unit}'),
                    subtitle: Text(
                        '${DateFormat('EEE, d MMM yyyy, HH:mm').format(v.dateTime)}${v.note.isEmpty ? '' : '\n${v.note}'}'),
                    isThreeLine: v.note.isNotEmpty,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => store.deleteVital(v.id),
                    ),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Reference ranges are general information only, not medical advice. Ask your doctor what is right for you.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Add reading'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddVitalScreen(type: _type)),
            ),
          ),
        );
      },
    );
  }
}

class AddVitalScreen extends StatefulWidget {
  final VitalType type;
  const AddVitalScreen({super.key, required this.type});

  @override
  State<AddVitalScreen> createState() => _AddVitalScreenState();
}

class _AddVitalScreenState extends State<AddVitalScreen> {
  final _value = TextEditingController();
  final _value2 = TextEditingController();
  final _note = TextEditingController();

  bool get _isBp => widget.type == VitalType.bloodPressure;

  @override
  void dispose() {
    _value.dispose();
    _value2.dispose();
    _note.dispose();
    super.dispose();
  }

  void _msg(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _save() {
    final v = double.tryParse(_value.text.replaceAll(',', '.'));
    final v2 = double.tryParse(_value2.text.replaceAll(',', '.'));
    if (v == null || v <= 0) return _msg('Please enter a valid number.');
    if (_isBp && (v2 == null || v2 <= 0)) {
      return _msg('Please enter both blood pressure numbers.');
    }
    store.addVital(Vital(
      id: newId(),
      type: widget.type,
      value: v,
      value2: _isBp ? v2 : null,
      dateTime: DateTime.now(),
      note: _note.text.trim(),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final numberFormatter =
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'));
    return Scaffold(
      appBar: AppBar(title: Text('Add ${widget.type.label.toLowerCase()}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _value,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [numberFormatter],
            decoration: InputDecoration(
              labelText: _isBp ? 'Systolic (upper)' : widget.type.label,
              suffixText: widget.type.unit,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_isBp) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _value2,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [numberFormatter],
              decoration: InputDecoration(
                labelText: 'Diastolic (lower)',
                suffixText: widget.type.unit,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'e.g. after exercise, fasting',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text('Save reading'),
          ),
        ],
      ),
    );
  }
}
