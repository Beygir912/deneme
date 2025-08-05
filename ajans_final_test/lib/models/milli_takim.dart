// lib/models/milli_takim.dart (SON VE DOĞRU HALİ)
import 'enums.dart';

class MilliTakim {
  final Bolge ulke;
  final String isim;
  final int itibar;
  final TeknikDirektorProfili teknikDirektorProfili;
  
  MilliTakim({
    required this.ulke,
    required this.isim,
    required this.itibar,
    required this.teknikDirektorProfili,
  });
}