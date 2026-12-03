import 'package:flutter/material.dart';

class Doctor {
  final String name;
  final String specialty;
  const Doctor(this.name, this.specialty);
}

const List<Doctor> doctors = [
  Doctor('Dr. Sarah Ahmed', 'Cardiology'),
  Doctor('Dr. Omar Hassan', 'Dermatology'),
  Doctor('Dr. Laila Mostafa', 'Pediatrics'),
  Doctor('Dr. Karim Nabil', 'Orthopedics'),
  Doctor('Dr. Mona Adel', 'General Practice'),
  Doctor('Dr. Youssef Fathy', 'Dentistry'),
];

const List<String> bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

const List<String> healthTips = [
  'Drink at least 8 glasses of water today.',
  'A 30-minute walk a day keeps your heart happy.',
  'Take your medicine at the same time every day.',
  'Aim for 7-8 hours of sleep tonight.',
  'Add a serving of vegetables to every meal.',
  'Take a short break from screens every hour.',
  'Never stop a prescription without asking your doctor.',
];

class Appointment {
  final String id;
  final String doctor;
  final String specialty;
  final DateTime dateTime;
  final String notes;
  bool done;

  Appointment({
    required this.id,
    required this.doctor,
    required this.specialty,
    required this.dateTime,
    this.notes = '',
    this.done = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctor': doctor,
        'specialty': specialty,
        'dateTime': dateTime.toIso8601String(),
        'notes': notes,
        'done': done,
      };

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        id: j['id'] as String,
        doctor: j['doctor'] as String,
        specialty: j['specialty'] as String,
        dateTime: DateTime.parse(j['dateTime'] as String),
        notes: (j['notes'] as String?) ?? '',
        done: (j['done'] as bool?) ?? false,
      );
}

class Medication {
  final String id;
  final String name;
  final String dosage;
  final List<String> times; // "HH:mm" (24h)

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.times,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'dosage': dosage, 'times': times};

  factory Medication.fromJson(Map<String, dynamic> j) => Medication(
        id: j['id'] as String,
        name: j['name'] as String,
        dosage: j['dosage'] as String,
        times: List<String>.from(j['times'] as List),
      );
}

class Dose {
  final Medication med;
  final String time;
  const Dose(this.med, this.time);
}

class Profile {
  String name;
  String bloodType;
  String allergies;
  bool darkMode;

  Profile({
    this.name = '',
    this.bloodType = '',
    this.allergies = '',
    this.darkMode = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'bloodType': bloodType,
        'allergies': allergies,
        'darkMode': darkMode,
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        name: (j['name'] as String?) ?? '',
        bloodType: (j['bloodType'] as String?) ?? '',
        allergies: (j['allergies'] as String?) ?? '',
        darkMode: (j['darkMode'] as bool?) ?? false,
      );
}

/// "08:00" -> TimeOfDay
TimeOfDay parseTime(String hhmm) {
  final p = hhmm.split(':');
  return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
}

/// TimeOfDay -> "08:00"
String timeToString(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String displayTime(BuildContext context, String hhmm) =>
    parseTime(hhmm).format(context);
