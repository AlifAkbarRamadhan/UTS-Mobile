/// Controller REST API menggunakan package http untuk resource rekomendasi_film di mockapi.io (Modul 12).
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:my_movie_list/models/rekomendasi_film.dart';

class HttpController extends GetxController {
  /// Ganti URL ini dengan endpoint resource `rekomendasi_film` dari project mockapi.io Anda.
  final RxString endpointUrl =
      'https://6b30df4e3e2ec0070e9d9aab.mockapi.io/MyMovieList'.obs;

  final RxList<RekomendasiFilm> daftarRekomendasi = <RekomendasiFilm>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchRekomendasi();
  }

  bool _isSuccessStatus(int statusCode) =>
      statusCode >= 200 && statusCode < 300;

  void _tampilkanError(String judul, String pesan) {
    Get.snackbar(
      judul,
      pesan,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.error_outline, color: Colors.white),
    );
  }

  /// Mengambil seluruh data rekomendasi film dari REST API (GET).
  Future<void> fetchRekomendasi() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final http.Response response = await http
          .get(Uri.parse(endpointUrl.value))
          .timeout(const Duration(seconds: 10));

      if (!_isSuccessStatus(response.statusCode)) {
        throw Exception(
          'Permintaan gagal (HTTP ${response.statusCode}). Pastikan URL mockapi.io valid.',
        );
      }

      final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
      daftarRekomendasi.assignAll(
        decoded
            .map((e) => RekomendasiFilm.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      daftarRekomendasi.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Menambahkan rekomendasi film baru ke REST API (POST).
  Future<bool> tambahRekomendasi({
    required String judul,
    required String genre,
    required String tahun,
    required String alasan,
  }) async {
    isLoading.value = true;
    try {
      final http.Response response = await http
          .post(
            Uri.parse(endpointUrl.value),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'judul': judul,
              'genre': genre,
              'tahun': tahun,
              'alasan': alasan,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (!_isSuccessStatus(response.statusCode)) {
        _tampilkanError(
          'Gagal Menambah Data',
          'Server mengembalikan status HTTP ${response.statusCode}.',
        );
        return false;
      }

      await fetchRekomendasi();
      Get.snackbar(
        'Berhasil',
        '"$judul" ditambahkan ke Rekomendasi API.',
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return true;
    } catch (e) {
      _tampilkanError('Gagal Menambah Data', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Memperbarui data rekomendasi film di REST API berdasarkan ID (PUT).
  Future<bool> updateRekomendasi(RekomendasiFilm item) async {
    isLoading.value = true;
    try {
      final http.Response response = await http
          .put(
            Uri.parse('${endpointUrl.value}/${item.id}'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(item.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      if (!_isSuccessStatus(response.statusCode)) {
        _tampilkanError(
          'Gagal Memperbarui Data',
          'Server mengembalikan status HTTP ${response.statusCode}.',
        );
        return false;
      }

      await fetchRekomendasi();
      Get.snackbar(
        'Diperbarui',
        '"${item.judul}" berhasil diperbarui.',
        backgroundColor: Colors.blue.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return true;
    } catch (e) {
      _tampilkanError('Gagal Memperbarui Data', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Menghapus data rekomendasi film dari REST API berdasarkan ID (DELETE).
  Future<bool> hapusRekomendasi(String id) async {
    isLoading.value = true;
    try {
      final http.Response response = await http
          .delete(Uri.parse('${endpointUrl.value}/$id'))
          .timeout(const Duration(seconds: 10));

      if (!_isSuccessStatus(response.statusCode)) {
        _tampilkanError(
          'Gagal Menghapus Data',
          'Server mengembalikan status HTTP ${response.statusCode}.',
        );
        return false;
      }

      await fetchRekomendasi();
      Get.snackbar(
        'Dihapus',
        'Rekomendasi berhasil dihapus dari API.',
        backgroundColor: Colors.deepOrange.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return true;
    } catch (e) {
      _tampilkanError('Gagal Menghapus Data', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Mengubah URL endpoint mockapi.io secara dinamis lalu memuat ulang data.
  Future<void> gantiEndpointUrl(String urlBaru) async {
    endpointUrl.value = urlBaru.trim();
    await fetchRekomendasi();
  }
}
