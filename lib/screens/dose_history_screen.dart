import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../store.dart';

// Member 1: history of the doses taken in the last two weeks.
class DoseHistoryScreen extends StatelessWidget {
  const DoseHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = [
      for (var i = 0; i < 14; i++)
        DateTime(today.year, today.month, today.day - i)
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Dose history')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: days.length,
          itemBuilder: (context, i) {
            final day = days[i];
            final taken = store.dosesTakenOn(day);
            final adherence = store.adherenceForDay(day);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            i == 0
                                ? 'Today'
                                : DateFormat('EEEE, d MMM').format(day),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (adherence != null)
                          Text('${(adherence * 100).round()}%'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (taken.isEmpty)
                      const Text('No doses recorded')
                    else
                      for (final d in taken)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(children: [
                            const Icon(Icons.check_circle,
                                size: 16, color: Colors.green),
                            const SizedBox(width: 6),
                            Text(
                                '${d.med.name} · ${displayTime(context, d.time)}'),
                          ]),
                        ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
