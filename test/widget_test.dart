/// Smoke test widget untuk memastikan aplikasi MyMovieList tampil dan navigasi 3 tab berjalan tanpa overflow.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/main.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.put(FilmController());
  });

  tearDown(Get.reset);

  testWidgets('Menampilkan 3 tab Bottom Navigation dan dapat berpindah tab', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyMovieListApp());
    await tester.pumpAndSettle();

    expect(find.text('MyMovieList'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Daftar Film'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.tap(find.text('Daftar Film'));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Nama Lengkap'), findsOneWidget);
  });
}
