import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/application.dart';

class ApplicationService {
  static const String _key = 'applications';

  Future<List<ApplicationModel>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final List data = jsonDecode(raw);
    return data
        .map((e) => ApplicationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _writeAll(List<ApplicationModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<List<ApplicationModel>> getForUser(String userId) async {
    final all = await _readAll();
    final list = all.where((a) => a.userId == userId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<List<ApplicationModel>> getForCompany(String companyId) async {
    final all = await _readAll();
    final list = all.where((a) => a.companyId == companyId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<bool> hasApplied(String userId, String companyId) async {
    final all = await _readAll();
    return all.any((a) => a.userId == userId && a.companyId == companyId);
  }

  Future<ApplicationModel> apply(ApplicationModel application) async {
    final all = await _readAll();
    final created = ApplicationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: application.userId,
      userName: application.userName,
      userAvatar: application.userAvatar,
      userSkill: application.userSkill,
      userEmail: application.userEmail,
      userPhone: application.userPhone,
      userDisability: application.userDisability,
      companyId: application.companyId,
      companyName: application.companyName,
      companyImage: application.companyImage,
      status: AppStatus.processing,
      createdAt: DateTime.now().toIso8601String(),
      biodata: application.biodata,
      cvName: application.cvName,
    );
    all.add(created);
    await _writeAll(all);
    return created;
  }

  Future<void> updateStatus(String id, String status) async {
    final all = await _readAll();
    final idx = all.indexWhere((a) => a.id == id);
    if (idx != -1) {
      all[idx] = all[idx].copyWith(status: status);
      await _writeAll(all);
    }
  }

  Future<void> setInterview(String id, DateTime when, String note) async {
    final all = await _readAll();
    final idx = all.indexWhere((a) => a.id == id);
    if (idx != -1) {
      all[idx] = all[idx].copyWith(
        status: AppStatus.interview,
        interviewAt: when.toIso8601String(),
        interviewNote: note,
      );
      await _writeAll(all);
    }
  }
}
