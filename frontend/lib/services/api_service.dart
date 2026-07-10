import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/models.dart';

class ApiService {
  // Secara default menggunakan IP emulator android (10.0.2.2) atau localhost
  static String get defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:3000/api'
        : 'http://localhost:3000/api';
  }

  // Alamat IP kustom yang bisa diubah oleh pengguna di aplikasi (sangat penting untuk testing di HP fisik)
  static String _customBaseUrl = '';
  
  static String get baseUrl => _customBaseUrl.isNotEmpty ? _customBaseUrl : defaultBaseUrl;

  static set baseUrl(String value) {
    _customBaseUrl = value;
  }

  // 1. Auth - Login
  static Future<User> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return User.fromJson(data['user']);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Gagal login.');
    }
  }

  // 2. Auth - Register
  static Future<User> register(String username, String password, String name) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'name': name,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return User.fromJson(data['user']);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Gagal mendaftar.');
    }
  }

  // 3. Get Patients (Apoteker only)
  static Future<List<User>> getPatients() async {
    final response = await http.get(Uri.parse('$baseUrl/patients'));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => User.fromJson({...json, 'role': 'pasien'})).toList();
    } else {
      throw Exception('Gagal mengambil data pasien.');
    }
  }

  // 4. Medicines - Get All
  static Future<List<Medicine>> getMedicines() async {
    final response = await http.get(Uri.parse('$baseUrl/medicines'));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Medicine.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil data obat.');
    }
  }

  // 5. Medicines - Add
  static Future<Medicine> addMedicine(String name, int stock, String unit, String dosage, String description) async {
    final response = await http.post(
      Uri.parse('$baseUrl/medicines'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'stock': stock,
        'unit': unit,
        'dosage': dosage,
        'description': description,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Medicine.fromJson(data['medicine']);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Gagal menambahkan obat.');
    }
  }

  // 6. Medicines - Update
  static Future<Medicine> updateMedicine(int id, String name, int stock, String unit, String dosage, String description) async {
    final response = await http.put(
      Uri.parse('$baseUrl/medicines/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'stock': stock,
        'unit': unit,
        'dosage': dosage,
        'description': description,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Medicine.fromJson(data['medicine']);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Gagal memperbarui obat.');
    }
  }

  // 7. Medicines - Delete
  static Future<void> deleteMedicine(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/medicines/$id'));

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Gagal menghapus obat.');
    }
  }

  // 8. Prescriptions - Get All or Filtered by Patient
  static Future<List<Prescription>> getPrescriptions({int? patientId}) async {
    String url = '$baseUrl/prescriptions';
    if (patientId != null) {
      url += '?patient_id=$patientId';
    }

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Prescription.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil data resep.');
    }
  }

  // 9. Prescriptions - Create
  static Future<void> createPrescription({
    required int patientId,
    required String patientName,
    required String notes,
    required List<PrescriptionItem> items,
  }) async {
    final itemsJson = items.map((item) => item.toJson()).toList();
    final response = await http.post(
      Uri.parse('$baseUrl/prescriptions'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'patient_id': patientId,
        'patient_name': patientName,
        'notes': notes,
        'items': itemsJson,
      }),
    );

    if (response.statusCode != 201) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Gagal membuat resep.');
    }
  }

  // 10. Prescriptions - Update Status
  static Future<void> updatePrescriptionStatus(int id, String status) async {
    final response = await http.put(
      Uri.parse('$baseUrl/prescriptions/$id/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Gagal memperbarui status resep.');
    }
  }
}
