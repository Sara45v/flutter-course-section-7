import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {

  static const String _usersKey = 'users';

  static const String _currentUserKey = 'currentUser';

  // Create a new account

  static Future<String?> signup(

      String username,

      String email,

      String password,

      ) async {

    final prefs = await SharedPreferences.getInstance();

    final usersJson = prefs.getString(_usersKey);

    final List<dynamic> users =

    usersJson == null ? [] : jsonDecode(usersJson);

    final exists = users.any(

          (user) => user['email'] == email,

    );

    if (exists) {

      return 'Email already exists';

    }

    users.add({

      'username': username,

      'email': email,

      'password': password,

    });

    await prefs.setString(_usersKey, jsonEncode(users));

    await prefs.setString(_currentUserKey, email);

    return null;

  }

  // Login

  static Future<String?> login(

      String email,

      String password,

      ) async {

    final prefs = await SharedPreferences.getInstance();

    final usersJson = prefs.getString(_usersKey);

    if (usersJson == null) {

      return 'No account found';

    }

    final List<dynamic> users = jsonDecode(usersJson);

    final user = users.cast<Map<String, dynamic>?>().firstWhere(

          (user) =>

      user != null &&

          user['email'] == email &&

          user['password'] == password,

      orElse: () => null,

    );

    if (user == null) {

      return 'Invalid email or password';

    }

    await prefs.setString(_currentUserKey, email);

    return null;

  }

  // Get current logged-in user

  static Future<String?> getCurrentUser() async {

    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_currentUserKey);

  }

  // Logout

  static Future<void> logout() async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_currentUserKey);

  }

}