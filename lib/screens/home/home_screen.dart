import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nusantara/services/artikel_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/grid_artikel_populer.dart';
import '../../widgets/grid_artikel_all.dart';
import '../../controllers/artikel_controller.dart';
import '../../models/artikel_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Blog> artikelAll = [];
  int page = 1;
  final int limit = 5;
  bool isloading = false;
  bool hasMore = true;
  late Future<List<Blog>> _futureArtikelPopuler;
  String name = "Hello";
  String username = "Username";
  String? avatarPath;

  Future<void> loadArtikel() async {
    if (isloading || !hasMore) return;

    setState(() => isloading = true);

    try {
      final result = await ArtikelServices.getArtikel(page, limit);
      final json = jsonDecode(result.body);

      final totalData = json['totalData']; // perbaikan
      final data = (json['data'] as List)
          .map((item) => Blog.fromJson(item))
          .toList();

      setState(() {
        artikelAll.addAll(data);
        if (artikelAll.length >= totalData) {
          hasMore = false;
        } else {
          page++;
        }
      });
    } catch (e) {
      debugPrint("Gagal memuat artikel: $e");
    } finally {
      setState(() => isloading = false);
    }
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      name = prefs.getString("Name") ?? "Hello";
      username = prefs.getString("username") ?? "Username";
      avatarPath = prefs.getString("profile_image");
    });
  }

  @override
  void initState() {
    super.initState();
    loadArtikel();
    loadProfile();
    _futureArtikelPopuler = ArtikelController.getArtikel(1, 4);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundImage:
                          avatarPath != null && File(avatarPath!).existsSync()
                          ? FileImage(File(avatarPath!))
                          : NetworkImage(
                                  'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR4-vKCDES8VMHWWWCUXr0o0KF3biBASREBrA&s',
                                )
                                as ImageProvider,
                    ),

                    const SizedBox(width: 10),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          username,
                          style: GoogleFonts.poppins(fontSize: 15),
                        ),
                      ],
                    ),

                    const Spacer(),

                    const Icon(
                      Icons.notifications,
                      color: Color(0xFFD1A824),
                      size: 30,
                    ),
                  ],
                ),
                SizedBox(height: 20),
                TextField(
                  decoration: InputDecoration(
                    hintText: "Cari Tempat Wisata",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Color(0xFFD1A824).withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    print("Kata kunci: $value"); //Dipakai untuk filter data
                  },
                ),
                SizedBox(height: 20),
                Text(
                  "Wisata Terpopuler",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                FutureBuilder(
                  future: _futureArtikelPopuler,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    } else if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    } else {
                      final artikelList = snapshot.data ?? [];
                      return Column(
                        children: [
                          GridArtikelPopuler(artikelList: artikelList),
                          SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            height: 90,
                            decoration: BoxDecoration(
                              color: Color(0xFFD1A824),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  Image.asset(
                                    "assets/icons/newspaper.png",
                                    width: 40,
                                    height: 40,
                                  ),
                                  SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Lihat Artikel Kamu",
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      Text(
                                        "Yuk, Mulai Buat Artikel Kamu Sendiri",
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Spacer(),
                                  CircleAvatar(
                                    backgroundColor: Colors.white,
                                    child: IconButton(
                                      onPressed: () {},
                                      icon: Icon(
                                        Icons.arrow_forward,
                                        color: Color(0xFFD1A824),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                        ],
                      );
                    }
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Artikel Lainnya",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      style: ButtonStyle(
                        padding: WidgetStateProperty.all(EdgeInsets.zero),
                        minimumSize: WidgetStateProperty.all(Size.zero),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () {},
                      child: Text(
                        "Lihat Semua",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Color(0xFFD1A824),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                GridArtikelAll(artikelList: artikelAll),
                const SizedBox(height: 10),
                if (hasMore)
                  Center(
                    child: ElevatedButton(
                      onPressed: isloading ? null : loadArtikel,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD1A824),
                      ),
                      child: isloading
                          ? const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              "Muat Lebih Banyak",
                              style: GoogleFonts.poppins(color: Colors.white),
                            ),
                    ),
                  )
                else
                  Center(child: Text("Tidak ada artikel lagi")),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
