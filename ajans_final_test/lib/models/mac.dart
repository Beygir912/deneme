// lib/models/mac.dart

import 'kulup.dart';

class Mac {
  final Kulup evSahibi;
  final Kulup deplasmanTakimi;
  int? evSahibiGol;
  int? deplasmanTakimiGol;
  bool oynandiMi;
  final int hafta; // Maçın hangi hafta oynanacağını belirtir

  Mac({
    required this.evSahibi,
    required this.deplasmanTakimi,
    required this.hafta,
    this.evSahibiGol,
    this.deplasmanTakimiGol,
    this.oynandiMi = false,
  });
}