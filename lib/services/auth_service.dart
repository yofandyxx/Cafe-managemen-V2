import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/models/user_model.dart';

class AuthService {
  final DatabaseHelper _db = DatabaseHelper();

  Future<User?> login(String username, String password) async {
    final users = await _db.queryWhere(
      'users',
      'username = ? AND password = ?',
      [username, password],
    );

    if (users.isNotEmpty) {
      return User.fromMap(users.first);
    }
    return null;
  }

  Future<bool> register(User user) async {
    try {
      await _db.insert('users', user.toMap());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<User>> getAllUsers() async {
    final users = await _db.query('users');
    return users.map((e) => User.fromMap(e)).toList();
  }

  Future<bool> updateUser(User user) async {
    try {
      await _db.update('users', user.toMap(), user.id!);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      await _db.delete('users', id);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isUsernameExists(String username) async {
    final users = await _db.queryWhere('users', 'username = ?', [username]);
    return users.isNotEmpty;
  }
}