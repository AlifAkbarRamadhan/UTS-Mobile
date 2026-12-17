/// Entry point aplikasi MyMovieList menggunakan GetMaterialApp dan Dependency Injection GetX.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(FilmController());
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
