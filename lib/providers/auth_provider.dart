import 'package:flutter/material.dart';
import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoggedIn = false;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _currentUser?.role == 'admin';

  Future<bool> login(String username, String password) async {
    debugPrint('🔐 [AUTH] Login attempt: username="$username"');
    
    try {
      final db = DatabaseHelper();
      final users = await db.queryWhere(
        'users',
        'username = ? AND password = ?',
        [username, password],
      );

      if (users.isNotEmpty) {
        _currentUser = User.fromMap(users.first);
        _isLoggedIn = true;
        debugPrint('✅ [AUTH] Login successful! User: ${_currentUser!.name}, Role: ${_currentUser!.role}');
        notifyListeners();
        return true;
      } else {
        debugPrint('❌ [AUTH] Login failed: Invalid username or password');
        return false;
      }
    } catch (e) {
      debugPrint('❌ [AUTH] Login error: $e');
      return false;
    }
  }

  void logout() {
    debugPrint('🚪 [AUTH] Logout: ${_currentUser?.name ?? "No user"}');
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}