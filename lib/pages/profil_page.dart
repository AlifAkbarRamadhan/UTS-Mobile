/// Tab Profil berisi form biodata 4 TextField dengan icon prefix, tombol Simpan, dan toggle Dark Mode GetX.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final FilmController _c = Get.find<FilmController>();
  late final TextEditingController _namaController;
  late final TextEditingController _nimController;
  late final TextEditingController _kelasController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: _c.namaLengkap.value);
    _nimController = TextEditingController(text: _c.nim.value);
    _kelasController = TextEditingController(text: _c.kelas.value);
    _emailController = TextEditingController(text: _c.email.value);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _kelasController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _simpanBiodata() {
    if (_namaController.text.trim().isEmpty) {
      _c.tampilkanErrorValidasi('Nama Lengkap tidak boleh kosong.');
      return;
    }
    _c.simpanProfil(
      nama: _namaController.text,
      nimBaru: _nimController.text,
      kelasBaru: _kelasController.text,
      emailBaru: _emailController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Pengguna')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  size: 46,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Text(
                _c.namaLengkap.value.isEmpty
                    ? 'Lengkapi Biodata Anda'
                    : _c.namaLengkap.value,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _namaController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nimController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'NIM',
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _kelasController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Kelas',
                prefixIcon: Icon(Icons.class_),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _simpanBiodata,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Simpan'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Obx(
                () => SwitchListTile(
                  secondary: Icon(
                    _c.isDarkMode.value
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                  ),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Ubah tampilan tema aplikasi (GetX)'),
                  value: _c.isDarkMode.value,
                  onChanged: _c.toggleDarkMode,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
