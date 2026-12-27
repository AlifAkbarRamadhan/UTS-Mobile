/// Controller Cloud Firestore untuk sinkronisasi real-time catatan & agenda nobar (Modul 13).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/models/catatan_nobar.dart';

class FirestoreController extends GetxController {
  static const String _collectionName = 'catatan_nobar';

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection(_collectionName);

  /// Stream real-time seluruh dokumen catatan nobar diurutkan terbaru.
  Stream<List<CatatanNobar>> streamCatatan() {
    if (!isFirebaseReady) {
      return Stream<List<CatatanNobar>>.error(
        Exception(
          'Firebase belum terkonfigurasi. Tambahkan google-services.json dan jalankan di emulator/perangkat Android.',
        ),
      );
    }

    return _collection
        .orderBy('updated_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(CatatanNobar.fromFirestore)
              .toList(),
        );
  }

  /// Menambahkan catatan nobar baru ke Cloud Firestore.
  Future<void> tambahCatatan(CatatanNobar item) async {
    if (!isFirebaseReady) {
      _showError('Firebase belum siap.');
      return;
    }
    try {
      await _collection.add(item.toFirestore());
      Get.snackbar(
        'Tersimpan ke Cloud',
        'Catatan nobar "${item.judulFilm}" berhasil dibagikan.',
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      _showError('Gagal menyimpan ke Firestore: $e');
    }
  }

  /// Memperbarui dokumen catatan nobar di Cloud Firestore berdasarkan ID.
  Future<void> updateCatatan(CatatanNobar item) async {
    if (!isFirebaseReady) {
      _showError('Firebase belum siap.');
      return;
    }
    try {
      await _collection.doc(item.id).update(item.toFirestore());
      Get.snackbar(
        'Diperbarui',
        'Catatan "${item.judulFilm}" berhasil diperbarui di Firestore.',
        backgroundColor: Colors.blue.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      _showError('Gagal memperbarui di Firestore: $e');
    }
  }

  /// Menghapus dokumen catatan nobar di Cloud Firestore berdasarkan ID.
  Future<void> deleteCatatan(String id) async {
    if (!isFirebaseReady) {
      _showError('Firebase belum siap.');
      return;
    }
    try {
      await _collection.doc(id).delete();
      Get.snackbar(
        'Dihapus',
        'Catatan nobar telah dihapus dari Firestore.',
        backgroundColor: Colors.deepOrange.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      _showError('Gagal menghapus dari Firestore: $e');
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Kesalahan Firestore',
      message,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }
}
