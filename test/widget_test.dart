import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditrack/models.dart';

// Member 5: automated tests for the app's data logic.
void main() {
  test('parseTime / timeToString round trip', () {
    final t = parseTime('08:05');
    expect(t.hour, 8);
    expect(t.minute, 5);
    expect(timeToString(const TimeOfDay(hour: 8, minute: 5)), '08:05');
    expect(minutesOfDay('01:30'), 90);
  });

  test('Appointment JSON round trip', () {
    final a = Appointment(
      id: '1',
      doctor: 'Dr. Test',
      specialty: 'Cardiology',
      dateTime: DateTime(2026, 12, 25, 10, 0),
      notes: 'bring results',
    );
    final b = Appointment.fromJson(a.toJson());
    expect(b.id, '1');
    expect(b.doctor, 'Dr. Test');
    expect(b.dateTime, DateTime(2026, 12, 25, 10, 0));
    expect(b.notes, 'bring results');
    expect(b.done, false);
  });

  test('Medication low stock is based on days left', () {
    final m = Medication(
        id: '1', name: 'A', dosage: '1', times: ['08:00', '20:00'], pillsLeft: 5);
    expect(m.lowStock, true); // 5 pills <= 3 days * 2 doses
    expect(m.daysLeft, 2);
    m.pillsLeft = 20;
    expect(m.lowStock, false);
    m.pillsLeft = null;
    expect(m.lowStock, false);
    expect(m.daysLeft, isNull);
  });

  test('Medication JSON keeps pillsLeft', () {
    final m = Medication(
        id: '1', name: 'A', dosage: '1', times: ['08:00'], pillsLeft: 12);
    expect(Medication.fromJson(m.toJson()).pillsLeft, 12);
  });

  test('Doctor slots respect days off and working hours', () {
    const d = Doctor('X', 'Y'); // 9-17, Friday off
    expect(slotsFor(d, DateTime(2026, 12, 25)), isEmpty); // Friday
    final saturday = slotsFor(d, DateTime(2026, 12, 26));
    expect(saturday.length, 8);
    expect(saturday.first, '09:00');
    expect(saturday.last, '16:00');
  });

  test('Vital display and JSON', () {
    final bp = Vital(
        id: '1',
        type: VitalType.bloodPressure,
        value: 120,
        value2: 80,
        dateTime: DateTime(2026, 12, 20, 9, 30));
    expect(bp.display, '120/80');
    final w = Vital(
        id: '2',
        type: VitalType.weight,
        value: 72.5,
        dateTime: DateTime(2026, 12, 20));
    expect(w.display, '72.5');
    final copy = Vital.fromJson(bp.toJson());
    expect(copy.type, VitalType.bloodPressure);
    expect(copy.value2, 80);
  });

  test('Profile keeps appearance settings', () {
    final p = Profile(textScale: 1.2, seedColor: 0xFF1E88E5, darkMode: true);
    final q = Profile.fromJson(p.toJson());
    expect(q.textScale, 1.2);
    expect(q.seedColor, 0xFF1E88E5);
    expect(q.darkMode, true);
  });
}
