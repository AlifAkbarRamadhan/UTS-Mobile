/// Widget reusable berupa barisan chip filter genre yang reaktif menggunakan GetX Obx.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';

class ChipFilter extends StatelessWidget {
  const ChipFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final FilmController c = Get.find<FilmController>();
    final List<String> pilihan = ['Semua', ...FilmController.daftarGenre];

    return SizedBox(
      height: 46,
      child: Obx(() {
        final String aktif = c.filterGenre.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: pilihan.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final String label = pilihan[index];
            final String nilai = label == 'Semua' ? '' : label;
            final bool isSelected = aktif == nilai;
            final Color chipColor = nilai.isEmpty
                ? Theme.of(context).colorScheme.primary
                : FilmController.warnaGenre(nilai);

            return ChoiceChip(
              label: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : null,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              selected: isSelected,
              selectedColor: chipColor,
              showCheckmark: false,
              onSelected: (_) => c.gantiFilter(nilai),
            );
          },
        );
      }),
    );
  }
}
