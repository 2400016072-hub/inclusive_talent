import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/company.dart';

/// Central API service that talks to the MockAPI backend.
class ApiService {
  static const String baseUrl = 'https://6a476626abfcbaade1185890.mockapi.io';

  // ---------------------------------------------------------------------------
  // USERS
  // ---------------------------------------------------------------------------
  Future<List<UserModel>> getUsers() async {
    final res = await http.get(Uri.parse('$baseUrl/users'));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => UserModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat data pengguna (${res.statusCode})');
  }

  Future<UserModel> getUser(String id) async {
    final res = await http.get(Uri.parse('$baseUrl/users/$id'));
    if (res.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(res.body));
    }
    throw Exception('Pengguna tidak ditemukan');
  }

  /// Simple login by matching email + password against MockAPI users.
  Future<UserModel?> login(String email, String password) async {
    final users = await getUsers();
    for (final u in users) {
      if (u.email.toLowerCase() == email.toLowerCase() &&
          u.password == password) {
        return u;
      }
    }
    return null;
  }

  Future<UserModel> register(UserModel user) async {
    final res = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(res.body));
    }
    throw Exception('Gagal mendaftar (${res.statusCode})');
  }

  Future<UserModel> updateUser(String id, UserModel user) async {
    final res = await http.put(
      Uri.parse('$baseUrl/users/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );
    if (res.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(res.body));
    }
    throw Exception('Gagal memperbarui profil (${res.statusCode})');
  }

  Future<bool> emailExists(String email) async {
    final users = await getUsers();
    return users.any((u) => u.email.toLowerCase() == email.toLowerCase());
  }

  // ---------------------------------------------------------------------------
  // COMPANIES
  // ---------------------------------------------------------------------------
  Future<List<CompanyModel>> getCompanies() async {
    final res = await http.get(Uri.parse('$baseUrl/company'));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => CompanyModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat data perusahaan (${res.statusCode})');
  }

  Future<CompanyModel> getCompany(String id) async {
    final res = await http.get(Uri.parse('$baseUrl/company/$id'));
    if (res.statusCode == 200) {
      return CompanyModel.fromJson(jsonDecode(res.body));
    }
    throw Exception('Perusahaan tidak ditemukan');
  }

  Future<CompanyModel> createCompany(CompanyModel company) async {
    final res = await http.post(
      Uri.parse('$baseUrl/company'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(company.toJson()),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      return CompanyModel.fromJson(jsonDecode(res.body));
    }
    throw Exception('Gagal menambah perusahaan (${res.statusCode})');
  }

  /// Login perusahaan dengan mencocokkan email + password.
  /// Perusahaan lama yang belum memiliki password dapat masuk dengan email saja.
  Future<CompanyModel?> loginCompany(String email, String password) async {
    final companies = await getCompanies();
    for (final c in companies) {
      if (c.email.toLowerCase() == email.toLowerCase()) {
        if (c.password.isEmpty || c.password == password) {
          return c;
        }
      }
    }
    return null;
  }

  Future<bool> companyEmailExists(String email) async {
    final companies = await getCompanies();
    return companies.any((c) => c.email.toLowerCase() == email.toLowerCase());
  }
}
