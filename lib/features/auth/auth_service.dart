import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

import 'package:local_auth/local_auth.dart';

enum UserType { viewer, admin, none }

class AuthService extends ChangeNotifier {
  UserType _userType = UserType.none;
  static const String _userTypeKey = 'userType';
  static const String _adminPinHash = "03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4"; // Hash for "1234"
  final LocalAuthentication auth = LocalAuthentication();

  UserType get userType => _userType;

  AuthService() {
    _loadUserType();
  }

  Future<void> _loadUserType() async {
    final prefs = await SharedPreferences.getInstance();
    final typeString = prefs.getString(_userTypeKey);
    if (typeString == 'viewer') {
      _userType = UserType.viewer;
    } else if (typeString == 'admin') {
      _userType = UserType.admin;
    } else {
      _userType = UserType.none;
    }
    notifyListeners();
  }

  Future<void> loginAsViewer() async {
    _userType = UserType.viewer;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userTypeKey, 'viewer');
    notifyListeners();
  }

  Future<bool> loginAsAdmin(String pin) async {
    var bytes = utf8.encode(pin);
    var digest = sha256.convert(bytes);
    if (digest.toString() == _adminPinHash) {
      _userType = UserType.admin;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userTypeKey, 'admin');
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();

      if (canAuthenticate) {
        final bool didAuthenticate = await auth.authenticate(
          localizedReason: 'Please authenticate to access Admin Mode',
        );

        if (didAuthenticate) {
          _userType = UserType.admin;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_userTypeKey, 'admin');
          notifyListeners();
          return true;
        }
      }
    } catch (e) {
      debugPrint('Error using biometrics: $e');
    }
    return false;
  }

  Future<void> logout() async {
    _userType = UserType.none;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userTypeKey);
    notifyListeners();
  }
}

