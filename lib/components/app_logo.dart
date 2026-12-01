import 'package:flutter/material.dart';
import 'app_styles.dart';

class AppLogo extends StatelessWidget {
  final double size; // Ukuran bisa diatur fleksibel nanti

  const AppLogo({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      // 1. Lingkaran Putih Luar + Border Merah + Shadow Lembut
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.redPrimary, // Border merah di luar lingkaran
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.30), // Shadow kecokelatan tetap dipertahankan
            blurRadius: 20,
            spreadRadius: 3,
            offset: const Offset(0, 05),
          ),
        ],
      ),
      // 2. Lingkaran Dalam (Warna krem tipis sesuai desain Figma)
      child: Padding(
        padding: EdgeInsets.all(size * 0.09), // Proporsional mengikuti ukuran logo
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFDFBF7), // Warna latar dalam lingkaran (krem sangat muda)
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: 3,
            ),
          ),
          child: Center(
            child: Icon(
              Icons.restaurant, // Lebih simetris di tengah dibanding restaurant_menu
              size: size * 0.42, // Menyesuaikan otomatis dengan parameter `size`
              color: const Color(0xFF8B4513), // Warna cokelat khas DapurKita
            ),
          ),
        ),
      ),
    );
  }
}