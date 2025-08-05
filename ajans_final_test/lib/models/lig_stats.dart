// lib/models/lig_stats.dart

import 'kulup.dart';

class LeagueStats {
  final Kulup kulup;
  int oynananMac = 0;
  int galibiyet = 0;
  int beraberlik = 0;
  int maglubiyet = 0;
  int atilanGol = 0;
  int yenilenGol = 0;

  LeagueStats({required this.kulup});

  int get averaj => atilanGol - yenilenGol;
  int get puan => (galibiyet * 3) + beraberlik;

  // Sezon sonunda istatistikleri sıfırlamak için
  void reset() {
    oynananMac = 0;
    galibiyet = 0;
    beraberlik = 0;
    maglubiyet = 0;
    atilanGol = 0;
    yenilenGol = 0;
  }
}