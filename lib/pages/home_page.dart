/// Halaman utama dengan Bottom Navigation 3 tab dan IndexedStack agar state tiap tab tetap terjaga.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/pages/beranda_page.dart';
import 'package:my_movie_list/pages/film_list_page.dart';
import 'package:my_movie_list/pages/profil_page.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final RxInt _selectedIndex = 0.obs;

  final List<Widget> _pages = const [
    BerandaPage(),
    FilmListPage(),
    ProfilPage(),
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
              label: 'Daftar Film',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
