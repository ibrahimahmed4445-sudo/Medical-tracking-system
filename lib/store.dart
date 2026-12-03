import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

String dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
String newId() => DateTime.now().microsecondsSinceEpoch.toString();

/// Single app-wide store. Data is saved locally on the phone.
final AppStore store = AppStore();

class AppStore extends ChangeNotifier {
  late SharedPreferences _prefs;
  List<Appointment> appointments = [];
  List<Medication> medications = [];
  Map<String, Set<String>> _taken = {}; // dayKey -> {"medId|HH:mm"}
  Profile profile = Profile();

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    appointments =
        _decodeList(_prefs.getString('appointments'), Appointment.fromJson);
    medications =
        _decodeList(_prefs.getString('medications'), Medication.fromJson);
    final takenRaw = _prefs.getString('taken');
    if (takenRaw != null) {
      _taken = (jsonDecode(takenRaw) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, Set<String>.from(v as List)));
    }
    final profRaw = _prefs.getString('profile');
    if (profRaw != null) {
      profile = Profile.fromJson(jsonDecode(profRaw) as Map<String, dynamic>);
    }
  }

  List<T> _decodeList<T>(String? raw, T Function(Map<String, dynamic>) f) {
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => f(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _save() async {
    await _prefs.setString('appointments',
        jsonEncode(appointments.map((e) => e.toJson()).toList()));
    await _prefs.setString('medications',
        jsonEncode(medications.map((e) => e.toJson()).toList()));
    await _prefs.setString(
        'taken', jsonEncode(_taken.map((k, v) => MapEntry(k, v.toList()))));
    await _prefs.setString('profile', jsonEncode(profile.toJson()));
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  // ---------- Appointments ----------
  bool hasConflict(DateTime dt) =>
      appointments.any((a) => !a.done && a.dateTime == dt);

  void addAppointment(Appointment a) {
    appointments.add(a);
    _changed();
  }

  void toggleAppointmentDone(String id) {
    final a = appointments.firstWhere((e) => e.id == id);
    a.done = !a.done;
    _changed();
  }

  void deleteAppointment(String id) {
    appointments.removeWhere((e) => e.id == id);
    _changed();
  }

  Appointment? nextAppointment() {
    final now = DateTime.now();
    final list = appointments
        .where((a) => !a.done && a.dateTime.isAfter(now))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list.isEmpty ? null : list.first;
  }

  // ---------- Medications ----------
  void addMedication(Medication m) {
    medications.add(m);
    _changed();
  }

  void deleteMedication(String id) {
    medications.removeWhere((m) => m.id == id);
    _changed();
  }

  List<Dose> todayDoses() {
    final doses = <Dose>[];
    for (final m in medications) {
      for (final t in m.times) {
        doses.add(Dose(m, t));
      }
    }
    doses.sort((a, b) => a.time.compareTo(b.time));
    return doses;
  }

  bool isTaken(String medId, String time, DateTime day) =>
      _taken[dayKey(day)]?.contains('$medId|$time') ?? false;

  void toggleTaken(String medId, String time) {
    final set = _taken.putIfAbsent(dayKey(DateTime.now()), () => <String>{});
    final key = '$medId|$time';
    if (!set.remove(key)) set.add(key);
    _changed();
  }

  /// Adherence (0..1) for the last 7 days, oldest first.
  List<MapEntry<DateTime, double>> weeklyAdherence() {
    final expected = medications.fold<int>(0, (s, m) => s + m.times.length);
    final ids = medications.map((m) => m.id).toSet();
    final today = DateTime.now();
    final result = <MapEntry<DateTime, double>>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(today.year, today.month, today.day - i);
      final takenCount = (_taken[dayKey(day)] ?? <String>{})
          .where((k) => ids.contains(k.split('|').first))
          .length;
      final value =
          expected == 0 ? 0.0 : (takenCount / expected).clamp(0.0, 1.0);
      result.add(MapEntry(day, value));
    }
    return result;
  }

  // ---------- Profile ----------
  void updateProfile({String? name, String? bloodType, String? allergies}) {
    if (name != null) profile.name = name;
    if (bloodType != null) profile.bloodType = bloodType;
    if (allergies != null) profile.allergies = allergies;
    _changed();
  }

  void setDarkMode(bool v) {
    profile.darkMode = v;
    _changed();
  }

  void clearAll() {
    appointments = [];
    medications = [];
    _taken = {};
    profile = Profile(darkMode: profile.darkMode);
    _changed();
  }
}
