import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/company.dart';
import '../services/api_service.dart';

enum AccountType { none, user, company }

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _user;
  CompanyModel? _company;
  bool _loading = false;

  UserModel? get user => _user;
  CompanyModel? get company => _company;
  bool get loading => _loading;

  AccountType get accountType {
    if (_user != null) return AccountType.user;
    if (_company != null) return AccountType.company;
    return AccountType.none;
  }

  bool get isLoggedIn => _user != null || _company != null;
  bool get isCompany => _company != null;

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  /// Restore session from local storage.
  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final rawUser = prefs.getString('user');
    final rawCompany = prefs.getString('company');
    if (rawUser != null) {
      _user = UserModel.fromJson(jsonDecode(rawUser));
    } else if (rawCompany != null) {
      _company = CompanyModel.fromJson(jsonDecode(rawCompany));
    }
    notifyListeners();
  }

  Future<void> _persistUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('company');
    if (_user != null) {
      final map = _user!.toJson();
      map['id'] = _user!.id;
      map['createdAt'] = _user!.createdAt;
      await prefs.setString('user', jsonEncode(map));
    }
  }

  Future<void> _persistCompany() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    if (_company != null) {
      final map = _company!.toJson();
      map['id'] = _company!.id;
      map['createdAt'] = _company!.createdAt;
      await prefs.setString('company', jsonEncode(map));
    }
  }

  // ---------------------------------------------------------------------------
  // USER (pencari kerja)
  // ---------------------------------------------------------------------------
  Future<String?> login(String email, String password) async {
    _setLoading(true);
    try {
      final u = await _api.login(email, password);
      if (u == null) {
        return 'Email atau kata sandi salah.';
      }
      _company = null;
      _user = u;
      await _persistUser();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> register(UserModel user) async {
    _setLoading(true);
    try {
      if (await _api.emailExists(user.email)) {
        return 'Email sudah terdaftar.';
      }
      _company = null;
      _user = await _api.register(user);
      await _persistUser();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> updateProfile(UserModel user) async {
    _setLoading(true);
    try {
      _user = await _api.updateUser(user.id, user);
      await _persistUser();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // COMPANY (perusahaan)
  // ---------------------------------------------------------------------------
  Future<String?> loginCompany(String email, String password) async {
    _setLoading(true);
    try {
      final c = await _api.loginCompany(email, password);
      if (c == null) {
        return 'Email atau kata sandi salah.';
      }
      _user = null;
      _company = c;
      await _persistCompany();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> registerCompany(CompanyModel company) async {
    _setLoading(true);
    try {
      if (await _api.companyEmailExists(company.email)) {
        return 'Email perusahaan sudah terdaftar.';
      }
      _user = null;
      _company = await _api.createCompany(company);
      await _persistCompany();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _user = null;
    _company = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    await prefs.remove('company');
    notifyListeners();
  }
}
