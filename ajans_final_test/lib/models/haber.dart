import 'enums.dart'; // YENİ: Merkezi enum dosyasını import ediyoruz.

// enum HaberTipi { ... } // SİLİNDİ

class Haber {
  final HaberTipi tip;
  final String baslik;
  final String detay;
  final int hafta;
  final int sezon;
  Haber({ required this.tip, required this.baslik, required this.detay, required this.hafta, required this.sezon });
}