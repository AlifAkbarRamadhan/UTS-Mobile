/// GetX Controller untuk mengelola daftar lokasi bioskop/tempat menonton dengan penyimpanan SQLite.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/helpers/database_helper.dart';
import 'package:my_movie_list/models/lokasi_place.dart';

class LokasiController extends GetxController {
  final RxList<LokasiPlace> daftarLokasi = <LokasiPlace>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    muatLokasi();
  }

  /// Memuat seluruh lokasi tersimpan dari SQLite.
  Future<void> muatLokasi() async {
    isLoading.value = true;
    try {
      final List<LokasiPlace> items =
          await DatabaseHelper.instance.readLocations();
      daftarLokasi.assignAll(items);
    } finally {
      isLoading.value = false;
    }
  }

  /// Menambahkan lokasi baru ke SQLite dan memperbarui list.
  Future<void> tambahLokasi(LokasiPlace place) async {
    await DatabaseHelper.instance.addLocation(place);
    await muatLokasi();
    Get.snackbar(
      'Lokasi Ditambahkan',
      '${place.nama} berhasil disimpan.',
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.location_on, color: Colors.white),
    );
  }

  /// Menghapus lokasi berdasarkan [id] dari SQLite.
  Future<void> hapusLokasi(String id) async {
    await DatabaseHelper.instance.deleteLocation(id);
    await muatLokasi();
    Get.snackbar(
      'Lokasi Dihapus',
      'Lokasi telah dihapus dari daftar.',
      backgroundColor: Colors.deepOrange.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }
}
