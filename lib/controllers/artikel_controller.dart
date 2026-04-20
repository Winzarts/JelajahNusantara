import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../widgets/bottomNavBar.dart';
import '../services/artikel_services.dart';
import '../models/artikel_model.dart';

class ArtikelController {
  static Future<List<Blog>> getArtikel(int page, int limit) async {
    final result = await ArtikelServices.getArtikel(page, limit);
    
    if (result.statusCode == 200) {
      final data = jsonDecode(result.body)['data'] as List<dynamic>;
      return data.map((item) => Blog.fromJson(item)).toList();
    } else {
      throw Exception('Gagal Memuat Artikel');
    }
  }

  static Future<List<Blog>> getMyArtikel(int page, int limit) async {
    final result = await ArtikelServices.getMyArtikel(page, limit);

    if (result.statusCode == 200) {
      final data = jsonDecode(result.body)['data'] as List<dynamic>?;
      return data?.map((item) => Blog.fromJson(item)).toList() ?? [];
    } else if (result.statusCode == 404) {
      throw ('Kamu Belum Pernah Buat Artikel');
    } else {
      throw ('Gagal Memuat Data ArtikelMu :(');
    }
  }

  static Future<String> createArtikel(
    File image,
    String title,
    String description,
    BuildContext context,
  ) async {
    final result = await ArtikelServices.createArtikel(image, title, description);
    final response = await http.Response.fromStream(result);

    print(response.statusCode);
    
    final objectResponse = jsonDecode(response.body);

    if (response.statusCode == 201) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Bottomnavbar()),
      );
      return objectResponse['message'] ?? 'Artikel Berhasil Dibuat';
    } else if (response.statusCode == 400) {
      final firstError = objectResponse['errors'][0];
      return firstError['message'] ?? 'Terjadi Kesalahan';
    } else {
      return objectResponse['message'] ?? 'Terjadi Kesalahan';
    }
  }

  static Future<String> updateArtikel({
    required String id,
    File? image,
    String? title,
    String? description,
    required BuildContext context,
  }) async {
    final result = await ArtikelServices.updateArtikel(
      id: id,
      image: image,
      title: title,
      description: description,
    );
    final response = await http.Response.fromStream(result);
    final ObjectResponse = jsonDecode(response.body);

    if (response.statusCode == 200) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Bottomnavbar()),
      );
      return ObjectResponse['message'] ?? 'Artikel Berhasil Diupdate';
    } else if (response.statusCode == 400) {
      final firstError = ObjectResponse['errors'][0];
      return firstError['message'] ?? 'Terjadi Kesalahan';
    } else {
      return ObjectResponse['message'] ?? 'Terjadi Kesalahan';
    }
  }

  static Future<String> deleteArtikel(String id, BuildContext context) async {
    final result = await ArtikelServices.deleteArtikel(id);
    final responseData = jsonDecode(result.body);

    if (result.statusCode == 200) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Bottomnavbar()),
      );
      return responseData['message'] ?? 'Artikel Berhasil Dihapus';
    } else {
      return responseData['message'] ?? 'Terjadi Kesalahan';
    }
  }
}