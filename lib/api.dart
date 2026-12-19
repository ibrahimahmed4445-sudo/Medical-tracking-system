import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// App-wide API client for the MediTrack server.
final Api api = Api();

class Api {
  String baseUrl = '';
  String token = '';
  String userName = '';
  String userEmail = '';
  bool guest = false; // user chose to continue without a server

  bool get loggedIn => token.isNotEmpty;

  void load(SharedPreferences p) {
    baseUrl = p.getString('serverUrl') ?? '';
    token = p.getString('token') ?? '';
    userName = p.getString('userName') ?? '';
    userEmail = p.getString('userEmail') ?? '';
    guest = p.getBool('guest') ?? false;
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('serverUrl', baseUrl);
    await p.setString('token', token);
    await p.setString('userName', userName);
    await p.setString('userEmail', userEmail);
    await p.setBool('guest', guest);
  }

  Future<void> setGuest(bool value) async {
    guest = value;
    await save();
  }

  static String normalizeUrl(String input) {
    var url = input.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    return url.replaceAll(RegExp(r'/+$'), '');
  }

  Future<dynamic> _request(String method, String path,
      {Map<String, dynamic>? body, bool auth = true}) async {
    http.Response res;
    try {
      final uri = Uri.parse('$baseUrl/api$path');
      final req = http.Request(method, uri);
      req.headers['Content-Type'] = 'application/json';
      if (auth && token.isNotEmpty) {
        req.headers['Authorization'] = 'Bearer $token';
      }
      if (body != null) req.body = jsonEncode(body);
      final streamed = await req.send().timeout(const Duration(seconds: 10));
      res = await http.Response.fromStream(streamed);
    } catch (_) {
      throw ApiException(
          'Cannot reach the server. Check the address and that both devices are on the same Wi-Fi.');
    }
    dynamic decoded;
    try {
      decoded = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {
      decoded = null;
    }
    if (res.statusCode >= 400) {
      if (decoded is Map && decoded['error'] != null) {
        throw ApiException(decoded['error'].toString());
      }
      throw ApiException('Server error (${res.statusCode})');
    }
    return decoded;
  }

  // ---------- Auth ----------
  Future<void> register(String name, String email, String password) async {
    final r = await _request('POST', '/auth/register',
        body: {'name': name, 'email': email, 'password': password},
        auth: false);
    await _applyAuth(r);
  }

  Future<void> login(String email, String password) async {
    final r = await _request('POST', '/auth/login',
        body: {'email': email, 'password': password}, auth: false);
    await _applyAuth(r);
  }

  Future<void> _applyAuth(dynamic r) async {
    token = r['token'] as String;
    final user = r['user'] as Map;
    userName = (user['name'] as String?) ?? '';
    userEmail = (user['email'] as String?) ?? '';
    guest = false;
    await save();
  }

  Future<void> logout() async {
    token = '';
    userName = '';
    userEmail = '';
    await save();
  }

  // ---------- Data ----------
  Future<Map<String, dynamic>> pull() async =>
      Map<String, dynamic>.from(await _request('GET', '/sync') as Map);

  Future<void> push(Map<String, dynamic> state) =>
      _request('PUT', '/sync', body: state);

  Future<void> addAppointment(Map<String, dynamic> a) =>
      _request('POST', '/appointments', body: a);

  Future<void> setAppointmentDone(String id, bool done) =>
      _request('PATCH', '/appointments/$id', body: {'done': done});

  Future<void> deleteAppointment(String id) =>
      _request('DELETE', '/appointments/$id');

  Future<void> addMedication(Map<String, dynamic> m) =>
      _request('POST', '/medications', body: m);

  Future<void> deleteMedication(String id) =>
      _request('DELETE', '/medications/$id');

  Future<void> setDose(String date, String key, bool taken) => _request('PUT',
      '/doses', body: {'date': date, 'key': key, 'taken': taken});

  Future<void> saveProfile(Map<String, dynamic> p) =>
      _request('PUT', '/profile', body: p);
}
