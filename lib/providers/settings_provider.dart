import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsProvider extends ChangeNotifier {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  bool _isDarkMode = false;
  int _defaultReminderMinutes = 10;
  bool _notificationPrompted = false;
  final bool _isLoading = false;

  bool get isDarkMode => _isDarkMode;
  int get defaultReminderMinutes => _defaultReminderMinutes;
  bool get notificationPrompted => _notificationPrompted;
  bool get isLoading => _isLoading;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void init() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        loadSettings(user.uid);
      } else {
        _isDarkMode = false;
        _defaultReminderMinutes = 10;
        _notificationPrompted = false;
        notifyListeners();
      }
    });
  }

  Future<void> loadSettings(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          _isDarkMode = data['darkMode'] ?? false;
          _defaultReminderMinutes = data['defaultReminderMinutes'] ?? 10;
          _notificationPrompted = data['notificationPrompted'] ?? false;
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  Future<void> setDarkMode(bool enabled) async {
    _isDarkMode = enabled;
    notifyListeners();
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      try {
        await _firestore.collection('users').doc(uid).set({
          'darkMode': enabled,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> setDefaultReminderMinutes(int minutes) async {
    _defaultReminderMinutes = minutes;
    notifyListeners();
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      try {
        await _firestore.collection('users').doc(uid).set({
          'defaultReminderMinutes': minutes,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> markNotificationPrompted() async {
    if (_notificationPrompted) return;
    _notificationPrompted = true;
    notifyListeners();
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      try {
        await _firestore.collection('users').doc(uid).set({
          'notificationPrompted': true,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }
}
