import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages app settings with persistence
class SettingsProvider extends ChangeNotifier {
  static const _kPushNotif = 'mk_push_notif';
  static const _kEmailNotif = 'mk_email_notif';
  static const _kEStatementNotif = 'mk_estatement_notif';
  static const _kLanguage = 'mk_language';

  bool _pushNotifEnabled = true;
  bool _emailNotifEnabled = true;
  bool _eStatementNotifEnabled = true;
  String _language = 'Bahasa Indonesia';

  bool get pushNotifEnabled => _pushNotifEnabled;
  bool get emailNotifEnabled => _emailNotifEnabled;
  bool get eStatementNotifEnabled => _eStatementNotifEnabled;
  String get language => _language;

  SettingsProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _pushNotifEnabled = prefs.getBool(_kPushNotif) ?? true;
    _emailNotifEnabled = prefs.getBool(_kEmailNotif) ?? true;
    _eStatementNotifEnabled = prefs.getBool(_kEStatementNotif) ?? true;
    _language = prefs.getString(_kLanguage) ?? 'Bahasa Indonesia';
    notifyListeners();
  }

  Future<void> togglePushNotif(bool value) async {
    _pushNotifEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPushNotif, value);
  }

  Future<void> toggleEmailNotif(bool value) async {
    _emailNotifEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEmailNotif, value);
  }

  Future<void> toggleEStatementNotif(bool value) async {
    _eStatementNotifEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEStatementNotif, value);
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguage, lang);
  }
}
