import 'package:intl/intl.dart';
import 'models.dart';
import 'store.dart';

/// Member 4: builds a plain-text health report that can be copied and shared
/// (for example pasted into a message to a doctor).
String buildReport() {
  final b = StringBuffer();
  final p = store.profile;
  final dateFmt = DateFormat('d MMM yyyy');
  final dateTimeFmt = DateFormat('d MMM yyyy, HH:mm');

  b.writeln('MEDITRACK HEALTH REPORT');
  b.writeln('Generated: ${dateTimeFmt.format(DateTime.now())}');
  b.writeln();

  b.writeln('PATIENT');
  b.writeln('Name: ${p.name.isEmpty ? '-' : p.name}');
  b.writeln('Blood type: ${p.bloodType.isEmpty ? '-' : p.bloodType}');
  b.writeln('Allergies: ${p.allergies.isEmpty ? '-' : p.allergies}');
  b.writeln();

  b.writeln('MEDICINES');
  if (store.medications.isEmpty) b.writeln('None recorded');
  for (final m in store.medications) {
    final stock = m.pillsLeft == null ? '' : ', ${m.pillsLeft} pills left';
    b.writeln('- ${m.name} (${m.dosage}) at ${m.times.join(', ')}$stock');
  }
  b.writeln();

  b.writeln('ADHERENCE');
  final a7 = store.averageAdherence(7);
  final a30 = store.averageAdherence(30);
  if (a7 == null) {
    b.writeln('No medicines to track');
  } else {
    b.writeln('Last 7 days: ${(a7 * 100).round()}%');
    b.writeln('Last 30 days: ${(a30! * 100).round()}%');
    b.writeln('Current streak: ${store.currentStreak()} days');
    b.writeln('Best streak (90 days): ${store.bestStreak()} days');
  }
  b.writeln();

  b.writeln('LATEST READINGS');
  var anyVital = false;
  for (final t in VitalType.values) {
    final v = store.latestVital(t);
    if (v != null) {
      anyVital = true;
      b.writeln('- ${t.label}: ${v.display} ${t.unit} (${dateFmt.format(v.dateTime)})');
    }
  }
  if (!anyVital) b.writeln('None recorded');
  b.writeln();

  b.writeln('UPCOMING APPOINTMENTS');
  final upcoming = store.appointments
      .where((a) => !a.done && a.dateTime.isAfter(DateTime.now()))
      .toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  if (upcoming.isEmpty) b.writeln('None');
  for (final a in upcoming) {
    b.writeln('- ${dateTimeFmt.format(a.dateTime)}: ${a.doctor} (${a.specialty})');
  }
  b.writeln();

  b.writeln('EMERGENCY CONTACTS');
  if (store.contacts.isEmpty) b.writeln('None recorded');
  for (final c in store.contacts) {
    b.writeln('- ${c.name}${c.relation.isEmpty ? '' : ' (${c.relation})'}: ${c.phone}');
  }
  return b.toString();
}
