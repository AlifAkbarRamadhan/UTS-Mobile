/// Halaman utama dengan Bottom Navigation 5 tab (Beranda, Daftar Film, Rekomendasi API, Komunitas, Lokasi).
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/pages/beranda_page.dart';
import 'package:my_movie_list/pages/film_list_page.dart';
import 'package:my_movie_list/pages/komunitas_firestore_page.dart';
import 'package:my_movie_list/pages/lokasi_page.dart';
import 'package:my_movie_list/pages/rekomendasi_api_page.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final RxInt _selectedIndex = 0.obs;

  final List<Widget> _pages = const [
    BerandaPage(),
    FilmListPage(),
    RekomendasiApiPage(),
    KomunitasFirestorePage(),
    LokasiPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(index: _selectedIndex.value, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex.value,
          onDestinationSelected: (index) => _selectedIndex.value = index,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.movie_outlined),
              selectedIcon: Icon(Icons.movie_rounded),
              label: 'Film',
            ),
            NavigationDestination(
              icon: Icon(Icons.public_outlined),
              selectedIcon: Icon(Icons.public),
              label: 'API',
            ),
            NavigationDestination(
              icon: Icon(Icons.forum_outlined),
              selectedIcon: Icon(Icons.forum),
              label: 'Nobar',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'Lokasi',
            ),
          ],
        ),
      ),
    );
  }
}
