import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../store.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        final now = DateTime.now();
        final doses = store.todayDoses();
        final taken =
            doses.where((d) => store.isTaken(d.med.id, d.time, now)).length;
        final progress = doses.isEmpty ? 0.0 : taken / doses.length;
        final next = store.nextAppointment();
        final week = store.weeklyAdherence();
        final name = store.profile.name.trim();
        final tipIndex =
            now.difference(DateTime(now.year)).inDays % healthTips.length;

        return Scaffold(
          appBar: AppBar(title: const Text('MediTrack')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(name.isEmpty ? 'Hello 👋' : 'Hello, $name 👋',
                  style: tt.headlineSmall),
              const SizedBox(height: 4),
              Text(DateFormat('EEEE, d MMMM yyyy').format(now)),
              const SizedBox(height: 16),

              // Today's doses
              Card(
                color: cs.primaryContainer,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onNavigate(2),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.medication, color: cs.onPrimaryContainer),
                          const SizedBox(width: 8),
                          Text("Today's doses",
                              style: tt.titleMedium
                                  ?.copyWith(color: cs.onPrimaryContainer)),
                        ]),
                        const SizedBox(height: 12),
                        if (doses.isEmpty)
                          Text('No medicines added yet. Tap to add one.',
                              style: TextStyle(color: cs.onPrimaryContainer))
                        else ...[
                          LinearProgressIndicator(
                              value: progress, minHeight: 8),
                          const SizedBox(height: 8),
                          Text('$taken of ${doses.length} taken',
                              style: TextStyle(color: cs.onPrimaryContainer)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // Next appointment
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.event)),
                  title: Text(next == null
                      ? 'No upcoming appointments'
                      : 'Next: ${next.doctor}'),
                  subtitle: Text(next == null
                      ? 'Tap to book one'
                      : '${next.specialty}\n${DateFormat('EEE, d MMM').format(next.dateTime)} at ${TimeOfDay.fromDateTime(next.dateTime).format(context)}'),
                  isThreeLine: next != null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => onNavigate(1),
                ),
              ),

              // Weekly adherence
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Last 7 days', style: tt.titleMedium),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final e in week)
                            Column(children: [
                              Container(
                                width: 24,
                                height: 4 + 56 * e.value,
                                decoration: BoxDecoration(
                                  color: e.value > 0
                                      ? cs.primary
                                      : cs.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(DateFormat('E').format(e.key).substring(0, 1),
                                  style: tt.labelSmall),
                            ]),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Health tip
              Card(
                child: ListTile(
                  leading: Icon(Icons.lightbulb_outline, color: cs.primary),
                  title: const Text('Health tip'),
                  subtitle: Text(healthTips[tipIndex]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
