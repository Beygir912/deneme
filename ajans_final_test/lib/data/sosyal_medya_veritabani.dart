// lib/data/sosyal_medya_veritabani.dart (DOĞRU HALİ)
import '../models/enums.dart';
import '../models/sosyal_medya_yorumu.dart';

class YorumSablonu {
  final String yazar;
  final String yazarHesap;
  final String metin;
  final YorumTipi tip;

  YorumSablonu({required this.yazar, required this.yazarHesap, required this.metin, required this.tip});
}

final Map<String, List<YorumSablonu>> sosyalMedyaSablonlari = {
  
  'IYI_PERFORMANS': [
    YorumSablonu(yazar: "Spor Spikeri", yazarHesap: "@spiker_erol", metin: "Bu akşam {OYUNCU_ISIM} sahanın her yerindeydi! {KULUP_ISIM} formasıyla harikalar yarattı.", tip: YorumTipi.Olumlu),
    YorumSablonu(yazar: "Taraftar Grubu", yazarHesap: "@fanatikler", metin: "Helal olsun sana {OYUNCU_ISIM}! İşte bu ruhu görmek istiyoruz!", tip: YorumTipi.Olumlu),
    YorumSablonu(yazar: "Futbol Analisti", yazarHesap: "@taktik_deha", metin: "{OYUNCU_ISIM}'nın bugünkü pozisyon bilgisi ders niteliğindeydi. Gerçek bir profesyonel.", tip: YorumTipi.Olumlu),
  ],
  'KOTU_PERFORMANS': [
    YorumSablonu(yazar: "Eski Futbolcu", yazarHesap: "@yorumcu_dede", metin: "{OYUNCU_ISIM} bugün yürüyecek hali yoktu. Bu formayla {KULUP_ISIM}'de oynayamaz.", tip: YorumTipi.Olumsuz),
    YorumSablonu(yazar: "Taraftar", yazarHesap: "@kombineli_biletci", metin: "Yeter artık {OYUNCU_ISIM}! Birazcık mücadele et! Verdiğimiz paralar haram olsun.", tip: YorumTipi.Olumsuz),
    YorumSablonu(yazar: "Gazeteci", yazarHesap: "@sondakika_spor", metin: "Büyük hayal kırıklığı... {OYUNCU_ISIM}'nın performansı {KULUP_ISIM} taraftarını çileden çıkardı.", tip: YorumTipi.Olumsuz),
  ],
  'TRANSFER_BASARILI': [
    YorumSablonu(yazar: "Transfer Gurusu", yazarHesap: "@transfer_fısıltı", metin: "{AJANS_ISIM} yine harika bir iş çıkardı. {OYUNCU_ISIM}'i {KULUP_ISIM}'e getirmek büyük başarı.", tip: YorumTipi.Olumlu),
    YorumSablonu(yazar: "Taraftar", yazarHesap: "@yeni_transferci", metin: "Hoş geldin {OYUNCU_ISIM}! Bu forma sana çok yakışacak!", tip: YorumTipi.Olumlu),
  ],
  'OYUNCU_SATILDI': [
    YorumSablonu(yazar: "Taraftar", yazarHesap: "@kalbi_kirik_taraftar", metin: "{OYUNCU_ISIM} nasıl satılır aklım almıyor! Yönetim istifa!", tip: YorumTipi.Olumsuz),
    YorumSablonu(yazar: "Finans Analisti", yazarHesap: "@ekonomist_spor", metin: "{KULUP_ISIM}, {OYUNCU_ISIM} satışından iyi bir gelir elde etti. Mantıklı bir hamle.", tip: YorumTipi.Notr),
  ],
  'SKANDAL': [
     YorumSablonu(yazar: "Magazin Sayfası", yazarHesap: "@magazin_bombasi", metin: "FLAŞ! {OYUNCU_ISIM}'nın gece kulübü görüntüleri ortaya çıktı! Menajeri {AJANS_ISIM} bu konuda ne yapacak?", tip: YorumTipi.Olumsuz),
     YorumSablonu(yazar: "Rakip Taraftar", yazarHesap: "@rakip_trol", metin: "Hahahahha {OYUNCU_ISIM}'e bak sen! Bizimkiler idman yaparken o alemde. :D", tip: YorumTipi.Olumsuz),
  ],
  'SPONSORLUK_ANLASMASI': [
    YorumSablonu(yazar: "Ekonomi Muhabiri", yazarHesap: "@finans_haber", metin: "{OYUNCU_ISIM}, ünlü marka {MARKA_ISIM} ile büyük bir sponsorluk anlaşması imzaladı. {AJANS_ISIM} için başarılı bir operasyon.", tip: YorumTipi.Olumlu),
    YorumSablonu(yazar: "Hayran", yazarHesap: "@fan_girl_99", metin: "Harika haber! {OYUNCU_ISIM} artık {MARKA_ISIM}'ın yüzü oldu, çok yakışır!", tip: YorumTipi.Olumlu),
  ],
  'SAKATLIK_HABERI': [
    YorumSablonu(yazar: "Kulüp Doktoru (Parodi)", yazarHesap: "@doktor_bey", metin: "Kötü haber... {OYUNCU_ISIM} antrenmanda sakatlandı ve bir süre sahalardan uzak kalacak. Geçmiş olsun.", tip: YorumTipi.Notr),
    YorumSablonu(yazar: "Endişeli Taraftar", yazarHesap: "@caresiz_fan", metin: "Olamaz, {OYUNCU_ISIM} yine mi sakatlandı? Bu adama ne oluyor böyle? #gecmisolsun", tip: YorumTipi.Olumsuz),
  ],
  'MILLI_TAKIMA_SECILDI': [
    YorumSablonu(yazar: "Milli Takım Sayfası", yazarHesap: "@MilliTakimFan", metin: "Gurur! {OYUNCU_ISIM}, gösterdiği performansla milli takım kadrosuna davet edildi! Tebrikler!", tip: YorumTipi.Olumlu),
    YorumSablonu(yazar: "Eski Milli Oyuncu", yazarHesap: "@efsane_kaptan", metin: "Genç kardeşimiz {OYUNCU_ISIM} ay-yıldızlı formayı sonuna kadar hak etti. Yolu açık olsun.", tip: YorumTipi.Olumlu),
  ],
  'SCOUT_KESFI': [
    YorumSablonu(yazar: "Altyapı Uzmanı", yazarHesap: "@GencYetenekAvcisi", metin: "{AJANS_ISIM}'in scoutları yine iş başında! {OYUNCU_ISIM} adını bir kenara not edin, bu çocuktan çok şey bekliyorum.", tip: YorumTipi.Notr),
    YorumSablonu(yazar: "Meraklı Taraftar", yazarHesap: "@kim_bu_cocuk", metin: "{AJANS_ISIM} kimsenin bilmediği {OYUNCU_ISIM} diye birini bulmuş. Bakalım 'wonderkid' mi, 'wonder-çöp' mü çıkacak...", tip: YorumTipi.Notr),
  ],
  'RAKIP_AKIL_CELME': [
    YorumSablonu(yazar: "Dedikodu Sayfası", yazarHesap: "@kulis_fısıltıları", metin: "BOMBA! Duyumlara göre rakip ajans, {AJANS_ISIM}'in yıldızı {OYUNCU_ISIM}'in aklını çelmiş. Yakında büyük bir ayrılık yaşanabilir!", tip: YorumTipi.Olumsuz),
  ],
};