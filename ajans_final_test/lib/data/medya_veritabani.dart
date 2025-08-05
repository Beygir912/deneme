// lib/data/medya_veritabani.dart (DOĞRU HALİ)
import '../models/medya_olayi.dart';
import '../models/oyuncu.dart';

MedyaOlayi transferDedikodusuSablonu(Oyuncu oyuncu, String kulupAdi) {
  return MedyaOlayi(
    olayTipi: "Transfer Dedikodusu",
    baslik: "${oyuncu.isim}'nın Geleceği",
    ilgiliOyuncu: oyuncu,
    soru: "Sayın menajer, son günlerde ${oyuncu.isim}'nın ${kulupAdi} kulübüne transfer olacağı yönündeki söylentiler hakkında ne diyeceksiniz?",
    cevaplar: [
      MedyaCevapSecenegi(
        metin: "${oyuncu.isim} şu an kulübüne odaklanmış durumda.",
        sonuc: (oyun, oyuncu) {
          return "Diplomatik bir yanıt verdin. Medya bu cevaptan bir manşet çıkaramadı.";
        },
      ),
      MedyaCevapSecenegi(
        metin: "Bu dedikodular asılsızdır. Oyuncum burada mutlu.",
        sonuc: (oyun, oyuncu) {
          final kulup = oyun.tumKulupler[oyuncu.kulup];
          if (kulup != null) {
            oyun.ajans.iliskiGelistir(kulup.isim, 5);
          }
          oyuncu.moral = (oyuncu.moral + 5).clamp(0, 100);
          return "Kulübe ve oyuncuna güven verdin. (Kulüp İlişkisi +5, ${oyuncu.isim} Moral +5)";
        },
      ),
      MedyaCevapSecenegi(
        metin: "$kulupAdi gibi bir kulübün ilgisi onur verici.",
        sonuc: (oyun, oyuncu) {
          final kulup = oyun.tumKulupler[oyuncu.kulup];
          if (kulup != null) {
            oyun.ajans.iliskiGelistir(kulup.isim, -5);
          }
          oyuncu.moral = (oyuncu.moral + 10).clamp(0, 100);
          oyuncu.akliCelindi = true;
          return "Transfer ateşini körükledin! ${oyuncu.isim} bu durumdan memnun ama kulübü rahatsız. (Kulüp İlişkisi -5, ${oyuncu.isim} Moral +10)";
        },
      ),
    ],
  );
}