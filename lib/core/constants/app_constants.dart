import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MainProductConfig {
  final String key;
  final String translationKey;
  final String fallbackLabel;
  final String unitKey;
  final Color cardColor;
  final Color accentColor;
  final double defaultPrice;
  final IconData icon;

  const MainProductConfig({
    required this.key,
    required this.translationKey,
    required this.fallbackLabel,
    required this.unitKey,
    required this.defaultPrice,
    required this.cardColor,
    required this.accentColor,
    required this.icon,
  });

  String get label => translationKey.tr;
  String get unit => unitKey.tr;
}

class AppConstants {
  AppConstants._();

  static const String defaultStationName = 'PRODHAN CNG & FILLING STATION';
  static const String defaultStationAddress =
      'D N Road Ponchoboti, Fatullah, Narayanganj';
  static const String defaultStationPhone = '+8801304430010';

  static const String othersKey = 'others';

  static const List<MainProductConfig> mainProducts = [
    MainProductConfig(
      key: 'octane',
      translationKey: 'product_octane',
      fallbackLabel: 'OCTANE',
      unitKey: 'unit_ltr',
      defaultPrice: 125.0,
      cardColor: Color(0xFF4A1259),
      accentColor: Color(0xFF8E246E),
      icon: Icons.local_gas_station_rounded,
    ),
    MainProductConfig(
      key: 'petrol',
      translationKey: 'product_petrol',
      fallbackLabel: 'PETROL',
      unitKey: 'unit_ltr',
      defaultPrice: 120.0,
      cardColor: Color(0xFF7B1F65),
      accentColor: Color(0xFFD9467A),
      icon: Icons.ev_station_rounded,
    ),
    MainProductConfig(
      key: 'diesel',
      translationKey: 'product_diesel',
      fallbackLabel: 'DIESEL',
      unitKey: 'unit_ltr',
      defaultPrice: 105.0,
      cardColor: Color(0xFF9D174D),
      accentColor: Color(0xFFF2707D),
      icon: Icons.gas_meter_rounded,
    ),
    MainProductConfig(
      key: 'loose_mobil',
      translationKey: 'product_loose_mobil',
      fallbackLabel: 'LOOSE MOBIL',
      unitKey: 'unit_ltr',
      defaultPrice: 450.0,
      cardColor: Color(0xFF240B36),
      accentColor: Color(0xFF6C1D5F),
      icon: Icons.oil_barrel_rounded,
    ),
  ];

  static MainProductConfig? findMainProduct(String key) {
    for (final product in mainProducts) {
      if (product.key == key) return product;
    }
    return null;
  }

  static const List<Map<String, dynamic>> defaultExtraItems = [
    {'name': 'Mobil Super 4T (1L)', 'price': 550.0},
    {'name': 'Mobil Super 2000 (1L)', 'price': 680.0},
    {'name': 'Mobil 1 Synthetic (1L)', 'price': 1250.0},
    {'name': 'Havoline Super 4T (1L)', 'price': 520.0},
    {'name': 'Servo 4T (1L)', 'price': 480.0},
    {'name': 'BP Visco (1L)', 'price': 540.0},
    {'name': 'Brake Oil (DOT 3/4)', 'price': 220.0},
    {'name': 'Distilled Water (1L)', 'price': 60.0},
    {'name': 'Grease (500g)', 'price': 250.0},
  ];
}
