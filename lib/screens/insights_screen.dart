import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../report.dart';
import '../store.dart';
import '../widgets/line_chart.dart';

// ===========================================================================
// Member 4: Insights (adherence statistics) and the shareable health report
// ===========================================================================
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  Future<void> _copyReport(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: buildReport()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Report copied. Paste it into a message or note.')));
  }

  Widget _statCard(BuildContext context, String label, String value, IconData icon) {
    final tt = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 4),
              Text(value, style: tt.headlineSmall),
              Text(label, style: tt.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final tt = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        final hasMeds = store.medications.isNotEmpty;
        final avg7 = store.averageAdherence(7);
        final avg30 = store.averageAdherence(30);
        final series = store.adherenceSeries(30);
        final perMed = store.perMedicineAdherence(30);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Insights'),
            actions: [
              IconButton(
                tooltip: 'Copy health report',
                icon: const Icon(Icons.copy_all_outlined),
                onPressed: () => _copyReport(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (!hasMeds)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                        'Add a medicine and tick your daily doses to see adherence statistics here.'),
                  ),
                )
              else ...[
                Row(children: [
                  _statCard(context, 'Last 7 days',
                      '${((avg7 ?? 0) * 100).round()}%', Icons.calendar_view_week),
                  _statCard(context, 'Last 30 days',
                      '${((avg30 ?? 0) * 100).round()}%', Icons.calendar_month),
                ]),
                Row(children: [
                  _statCard(context, 'Current streak',
                      '${store.currentStreak()} days', Icons.local_fire_department_outlined),
                  _statCard(context, 'Best streak',
                      '${store.bestStreak()} days', Icons.emoji_events_outlined),
                ]),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily adherence, last 30 days (%)',
                            style: tt.titleMedium),
                        const SizedBox(height: 12),
                        LineChart(
                          values: [for (final e in series) e.value * 100],
                          color: cs.primary,
                          height: 150,
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('By medicine (30 days)', style: tt.titleMedium),
                        const SizedBox(height: 8),
                        for (final e in perMed) ...[
                          Row(children: [
                            Expanded(child: Text(e.key.name)),
                            Text('${(e.value * 100).round()}%'),
                          ]),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(value: e.value, minHeight: 8),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Health report', style: tt.titleMedium),
                      const SizedBox(height: 4),
                      const Text(
                          'A summary of your profile, medicines, adherence, readings and appointments that you can share with your doctor.'),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _copyReport(context),
                        icon: const Icon(Icons.copy),
                        label: const Text('Copy report'),
                      ),
                      const SizedBox(height: 12),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text('Preview'),
                        children: [SelectableText(buildReport())],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
