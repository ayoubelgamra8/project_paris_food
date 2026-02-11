import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  int _tableCount = 12;
  String _displayName = '';
  String _displayIP = '';
  bool _useDarkTheme = true;

  int get tableCount => _tableCount;
  String get displayName => _displayName;
  String get displayIP => _displayIP;
  bool get useDarkTheme => _useDarkTheme;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _tableCount = prefs.getInt('tableCount') ?? 12;
    _displayName = prefs.getString('displayName') ?? '';
    _displayIP = prefs.getString('displayIP') ?? '';
    _useDarkTheme = prefs.getBool('useDarkTheme') ?? true;
    notifyListeners();
  }

  Future<void> setTableCount(int count) async {
    if (count < 1) return;
    _tableCount = count;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tableCount', count);
    notifyListeners();
  }

  Future<void> updateDisplayInfo(String name, String ip) async {
    _displayName = name;
    _displayIP = ip;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('displayName', name);
    await prefs.setString('displayIP', ip);
    notifyListeners();
  }

  Future<void> setTheme(bool value) async {
    _useDarkTheme = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('useDarkTheme', value);
    notifyListeners();
  }
}
