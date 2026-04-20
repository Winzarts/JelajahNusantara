import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/bottomNavBar.dart';
import '../services/auth_services.dart';
import '../screens/auth/Login_screen.dart';
import '../models/user_model.dart';

class AuthControllers {
  static Future<String> register(
    BuildContext context,
    String name,
    String username,
    String password,
  ) async {
    final result = await AuthServices.register(name, username, password);
    final responseData = jsonDecode(result.body); //decode String ke Map (flutter object to json)

    if (result.statusCode == 200) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen())
      );
      return responseData['message'] ?? "Registrasi berhasil";
    } else {
      if (result.statusCode == 400) {
        final firstError = responseData['errors'][0];
        return (firstError['message'] ?? "Terjadi Kesalahan");
      } else {
        return (responseData['message'] ?? "Terjadi Kesalahan");
      }
    }
  }

  static Future<String> login(
    BuildContext context,
    String username,
    String password,
  ) async {
    final result = await AuthServices.login(username, password);
    final responseData = jsonDecode(result.body);

    if (result.statusCode == 200) {
      //Mengambil token dari response setelah login
      final token = responseData['token'];

      //token akan disimpan pada shared_preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

      //Setelah itu token akan digunakan untuk memverifikasi pengguna dan pengguna akan berpindah ke menu home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Bottomnavbar()),
      );

      return responseData['message'] ?? "Login Berhasil";
    } else {
      if (result.statusCode == 400) {
        final firstError = responseData['errors'][0];
        return (firstError['message'] ?? "Terjadi Kesalahan");
      }
      return (responseData['message'] ?? "Login Gagal");
    }
  }

  static Future<User> getProfile() async {
    final result = await AuthServices.getProfile();
    final responseData = jsonDecode(result.body);

    if (result.statusCode == 200) {
      final data = responseData['data'];
      return User.fromJson(data);
    } else {
      throw (responseData['message'] ?? "Terjadi Kesalahan Saat Memuat Data User");
    }
  }

  static Future<String> logout(BuildContext context) async {
    final result = await AuthServices.logout();
    final responseData = jsonDecode(result.body);

    if (result.statusCode == 200) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
      return responseData['message'] ?? "Logout Berhasil";
    } else {
      return responseData['message'] ?? "Logout Gagal";
    }
  }
}