/// Entry point aplikasi MyMovieList menggunakan GetMaterialApp, Dependency Injection GetX, dan inisialisasi Firebase.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/controllers/firestore_controller.dart';
import 'package:my_movie_list/controllers/http_controller.dart';
import 'package:my_movie_list/controllers/lokasi_controller.dart';
import 'package:my_movie_list/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase belum terkonfigurasi: $e');
  }

  Get.put(FilmController());
  Get.put(LokasiController());
  Get.put(HttpController());
  Get.put(FirestoreController());

  runApp(const MyMovieListApp());
}

class MyMovieListApp extends StatelessWidget {
  const MyMovieListApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color seedColor = Color(0xFF1E3A8A);

    return GetMaterialApp(
      title: 'MyMovieList',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      ),
      home: HomePage(),
    );
  }
}
