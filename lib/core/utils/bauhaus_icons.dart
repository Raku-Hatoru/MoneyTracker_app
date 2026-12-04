import 'package:flutter/material.dart';

class BauhausIconOption {
  const BauhausIconOption(this.key, this.label, this.icon);

  final String key;
  final String label;
  final IconData icon;
}

class BauhausIcons {
  static const List<BauhausIconOption> options = [
    BauhausIconOption('payments', 'Gaji', Icons.payments_outlined),
    BauhausIconOption('restaurant', 'Makan', Icons.restaurant_outlined),
    BauhausIconOption('local_cafe', 'Kopi', Icons.local_cafe_outlined),
    BauhausIconOption('directions_car', 'Trans', Icons.directions_car_outlined),
    BauhausIconOption('train', 'Kereta', Icons.train_outlined),
    BauhausIconOption('receipt_long', 'Tagihan', Icons.receipt_long_outlined),
    BauhausIconOption('movie', 'Hiburan', Icons.movie_outlined),
    BauhausIconOption('shopping_bag', 'Belanja', Icons.shopping_bag_outlined),
    BauhausIconOption('home', 'Rumah', Icons.home_outlined),
    BauhausIconOption('bolt', 'Listrik', Icons.bolt_outlined),
    BauhausIconOption('trending_up', 'Invest', Icons.trending_up_outlined),
    BauhausIconOption('savings', 'Tabung', Icons.savings_outlined),
    BauhausIconOption('school', 'Edukasi', Icons.school_outlined),
    BauhausIconOption('favorite', 'Sehat', Icons.favorite_border),
    BauhausIconOption('work', 'Kerja', Icons.work_outline),
    BauhausIconOption('category', 'Lainnya', Icons.category_outlined),
  ];

  static const List<String> paletteHexes = [
    '#B7102A',
    '#FDAB12',
    '#465B8B',
    '#1C1B1B',
    '#2A7F62',
    '#D95D39',
    '#6B4E71',
    '#0081A7',
  ];

  static IconData resolve(String key) {
    for (final option in options) {
      if (option.key == key) return option.icon;
    }
    return Icons.category_outlined;
  }

  static Color parseHex(String hex, {Color fallback = const Color(0xFF1C1B1B)}) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length != 6) return fallback;
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    return parsed != null ? Color(parsed) : fallback;
  }
}
