/// Halaman Kamera untuk mengambil foto poster film dengan preview, switch kamera, thumbnail 60x60, dan ModalBottomSheet.
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/widgets/platform_image.dart';

class KameraFilmPage extends StatefulWidget {
  final String filmId;

  const KameraFilmPage({super.key, required this.filmId});

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage> {
  final FilmController _c = Get.find<FilmController>();

  List<CameraDescription> _cameras = [];
  CameraController? _cameraController;
  int _selectedCameraIndex = 0;

  final RxBool _isInitialized = false.obs;
  final RxBool _isTakingPicture = false.obs;
  final RxnString _errorMessage = RxnString();
  final RxnString _capturedPath = RxnString();

  @override
  void initState() {
    super.initState();
    _initCameras();
  }

  Future<void> _initCameras() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _errorMessage.value = 'Kamera tidak tersedia pada perangkat ini.';
        return;
      }

      // Default menggunakan kamera belakang jika tersedia
      final int backIndex = _cameras.indexWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
      );
      _selectedCameraIndex = backIndex != -1 ? backIndex : 0;
      await _setupCameraController(_cameras[_selectedCameraIndex]);
    } catch (e) {
      _errorMessage.value = 'Gagal menginisialisasi kamera: $e';
    }
  }

  Future<void> _setupCameraController(CameraDescription camera) async {
    _isInitialized.value = false;
    final CameraController? oldController = _cameraController;
    _cameraController = null;
    await oldController?.dispose();

    final CameraController newController = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await newController.initialize();
      if (!mounted) {
        await newController.dispose();
        return;
      }
      _cameraController = newController;
      _errorMessage.value = null;
      _isInitialized.value = true;
    } catch (e) {
      await newController.dispose();
      _errorMessage.value = 'Tidak dapat membuka kamera: $e';
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) {
      Get.snackbar(
        'Info Kamera',
        'Perangkat hanya memiliki satu kamera.',
        backgroundColor: Colors.blueGrey.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(12),
      );
      return;
    }
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupCameraController(_cameras[_selectedCameraIndex]);
  }

  Future<void> _capturePhoto() async {
    final CameraController? controller = _cameraController;
    if (controller == null ||
        !controller.value.isInitialized ||
        _isTakingPicture.value) {
      return;
    }

    try {
      _isTakingPicture.value = true;
      final XFile file = await controller.takePicture();
      _capturedPath.value = file.path;
    } catch (e) {
      _c.tampilkanErrorValidasi('Gagal mengambil foto: $e');
    } finally {
      _isTakingPicture.value = false;
    }
  }

  void _bukaPreviewBottomSheet(String path) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(sheetContext).size.height * 0.6,
                    ),
                    child: buildPlatformImage(
                      path,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Get.back<void>(),
                        icon: const Icon(Icons.close),
                        label: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          _c.setPosterPath(widget.filmId, path);
                          Get.back<void>(); // Tutup ModalBottomSheet
                          Get.back<void>(); // Kembali ke halaman Detail
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Gunakan Foto Ini'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Kamera Poster'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (_errorMessage.value != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.no_photography_outlined,
                    color: Colors.white70,
                    size: 56,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage.value!,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        if (!_isInitialized.value || _cameraController == null) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            Center(child: CameraPreview(_cameraController!)),

            // Thumbnail 60x60 di pojok kanan atas setelah capture
            if (_capturedPath.value != null)
              Positioned(
                top: 16,
                right: 16,
                child: GestureDetector(
                  onTap: () => _bukaPreviewBottomSheet(_capturedPath.value!),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 2),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(color: Colors.black54, blurRadius: 6),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: buildPlatformImage(
                      _capturedPath.value!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

            // Kontrol bawah: Switch Camera & Capture Button
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton.filledTonal(
                    onPressed: _switchCamera,
                    icon: const Icon(Icons.cameraswitch_rounded),
                    iconSize: 28,
                    tooltip: 'Ganti Kamera',
                  ),
                  GestureDetector(
                    onTap: _isTakingPicture.value ? null : _capturePhoto,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        color: _isTakingPicture.value
                            ? Colors.grey
                            : Colors.white.withValues(alpha: 0.25),
                      ),
                      child: Center(
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
