import '../oyun.dart';
import 'oyuncu.dart';

// Bir basın toplantısını veya röportajı temsil eder.
class MedyaOlayi {
  final String olayTipi; // Örn: "Transfer Dedikodusu", "Maç Sonu"
  final String baslik;
  final String soru;
  final List<MedyaCevapSecenegi> cevaplar;
  
  // Bu olayın hangi oyuncuyla ilgili olduğunu bilmemiz gerek.
  final Oyuncu ilgiliOyuncu; 

  MedyaOlayi({
    required this.olayTipi,
    required this.baslik,
    required this.soru,
    required this.cevaplar,
    required this.ilgiliOyuncu,
  });
}

// Oyuncunun verebileceği her bir cevabı temsil eder.
class MedyaCevapSecenegi {
  final String metin;
  // Sonuç fonksiyonu, artık hangi oyuncu ve oyun üzerinde etki yaratacağını biliyor.
  final String Function(Oyun oyun, Oyuncu oyuncu) sonuc;

  MedyaCevapSecenegi({
    required this.metin,
    required this.sonuc,
  });
}