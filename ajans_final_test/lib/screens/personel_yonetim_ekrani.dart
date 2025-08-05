// lib/screens/personel_yonetim_ekrani.dart (DÜZELTİLMİŞ)
import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/personel.dart';
import '../utils/formatters.dart';
import '../models/enums.dart';

class PersonelYonetimEkrani extends StatefulWidget {
  final Oyun oyun;
  const PersonelYonetimEkrani({super.key, required this.oyun});

  @override
  State<PersonelYonetimEkrani> createState() => _PersonelYonetimEkraniState();
}

class _PersonelYonetimEkraniState extends State<PersonelYonetimEkrani> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<Personel> adaylar;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    adaylar = widget.oyun.personelAdaylariOlustur();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _personelIseAl(Personel aday) {
    final sonuc = widget.oyun.personelIseAl(aday);
    if (!mounted) return;
    _showSnackbar(sonuc['message'], isError: !sonuc['success']);
    if (sonuc['success']) {
      setState(() {
        adaylar.remove(aday);
      });
    }
  }

  void _personelKov(Personel personel) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("${personel.isim} İşten Çıkar"),
        content: Text("${personel.isim} personelini işten çıkarmak istediğine emin misin? Bu işlem tazminat ödemeni ve saygınlık kaybetmeni gerektirecektir."),
        actions: [
          TextButton(child: const Text("İptal"), onPressed: () => Navigator.of(ctx).pop()),
          TextButton(
            child: const Text("Kov", style: TextStyle(color: Colors.red)),
            onPressed: () {
              final sonuc = widget.oyun.ajans.personelKov(personel);
              Navigator.of(ctx).pop();
              if (!mounted) return;
              _showSnackbar(sonuc['message'], isError: !sonuc['success']);
              setState(() {});
            },
          ),
        ],
      ),
    );
  }

  void _yeniAdaylarGetir() {
    if (widget.oyun.aksiyonPuani < 1) {
      _showSnackbar("Yeni aday listesi için yeterli Aksiyon Puanı (AP) yok!", isError: true);
      return;
    }
    setState(() {
      widget.oyun.aksiyonPuani--;
      adaylar = widget.oyun.personelAdaylariOlustur();
      _showSnackbar("İş piyasası yenilendi. (-1 AP)");
    });
  }
  
  void _showSnackbar(String message, {bool isError = false}) {
     if (!mounted) return;
     ScaffoldMessenger.of(context).hideCurrentSnackBar();
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Personel Yönetimi"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.badge), text: "Ekibim"),
            Tab(icon: Icon(Icons.work), text: "İş Piyasası"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEkibimTab(),
          _buildIsPiyasasiTab(),
        ],
      ),
    );
  }

  Widget _buildEkibimTab() {
    final personelListesi = widget.oyun.ajans.personelListesi;
    return personelListesi.isEmpty
        ? const Center(child: Text("Henüz bir personelin yok.", style: TextStyle(fontSize: 16)))
        : ListView(
            padding: const EdgeInsets.all(8),
            children: [
              // DÜZELTİLDİ: PersonelTuru -> PersonelRolu ve PascalCase -> lowerCamelCase
              _buildKapasiteGostergesi(PersonelRolu.scout, widget.oyun.ajans.mevcutScoutSayisi, widget.oyun.ajans.maxScoutSlotlari),
              ...personelListesi.whereType<Scout>().map((p) => _buildPersonelKarti(p)),
              _buildKapasiteGostergesi(PersonelRolu.finansDanismani, widget.oyun.ajans.mevcutFinansDanismaniSayisi, widget.oyun.ajans.maxFinansDanismaniSlotlari),
              ...personelListesi.whereType<FinansDanismani>().map((p) => _buildPersonelKarti(p)),
              _buildKapasiteGostergesi(PersonelRolu.halklaIliskilerUzmani, widget.oyun.ajans.mevcutHalklaIliskilerSayisi, widget.oyun.ajans.maxHalklaIliskilerSlotlari),
              ...personelListesi.whereType<HalklaIliskilerUzmani>().map((p) => _buildPersonelKarti(p)),
              _buildKapasiteGostergesi(PersonelRolu.avukat, widget.oyun.ajans.mevcutAvukatSayisi, widget.oyun.ajans.maxAvukatSlotlari),
              ...personelListesi.whereType<Avukat>().map((p) => _buildPersonelKarti(p)),
              _buildKapasiteGostergesi(PersonelRolu.sosyalMedyaMenajeri, widget.oyun.ajans.mevcutSosyalMedyaSayisi, widget.oyun.ajans.maxSosyalMedyaSlotlari),
              ...personelListesi.whereType<SosyalMedyaMenajeri>().map((p) => _buildPersonelKarti(p)),
            ],
          );
  }

  Widget _buildIsPiyasasiTab() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: adaylar.length,
            itemBuilder: (ctx, index) {
              final aday = adaylar[index];
              return _buildAdayKarti(aday);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text("Yeni Adaylar Getir (1 AP)"),
            onPressed: _yeniAdaylarGetir,
          ),
        )
      ],
    );
  }

  Widget _buildPersonelKarti(Personel personel) {
    return Card(
      child: ListTile(
        leading: _getPersonelIcon(personel),
        title: Text("${personel.isim} (Seviye ${personel.seviye})"),
        subtitle: Text("Maaş: ${formatCurrency(personel.maas)}"),
        trailing: IconButton(
          icon: const Icon(Icons.person_remove, color: Colors.red),
          onPressed: () => _personelKov(personel),
          tooltip: "İşten Çıkar",
        ),
      ),
    );
  }
  
  Widget _buildAdayKarti(Personel aday) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            ListTile(
              leading: _getPersonelIcon(aday),
              title: Text("${aday.isim} (Seviye ${aday.seviye})"),
              // DÜZELTİLDİ: aday.tur -> aday.rol
              subtitle: Text("${_getPersonelRolAdi(aday.rol)} - Maaş: ${formatCurrency(aday.maas)}"),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(_getPersonelYetenekleri(aday), style: Theme.of(context).textTheme.bodySmall),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                child: const Text("İşe Al"),
                onPressed: () => _personelIseAl(aday),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKapasiteGostergesi(PersonelRolu rol, int mevcut, int maks) { // DÜZELTİLDİ
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(_getPersonelRolAdi(rol), style: Theme.of(context).textTheme.titleMedium), // DÜZELTİLDİ
          Text("$mevcut / $maks", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: mevcut >= maks ? Colors.red : Colors.black87)),
        ],
      ),
    );
  }
  
  String _getPersonelRolAdi(PersonelRolu rol) { // DÜZELTİLDİ
    switch (rol) {
      case PersonelRolu.scout: return "Scout";
      case PersonelRolu.finansDanismani: return "Finans Danışmanı";
      case PersonelRolu.halklaIliskilerUzmani: return "Halkla İlişkiler Uzmanı";
      case PersonelRolu.avukat: return "Avukat";
      case PersonelRolu.sosyalMedyaMenajeri: return "Sosyal Medya Menajeri";
    }
  }

  String _getPersonelYetenekleri(Personel p) {
    if (p is Scout) return "Gözlem: ${p.gozlemYetenegi} | Ağ: ${p.agYetenegi}";
    if (p is FinansDanismani) return "Pazarlık: ${p.pazarlikGucu} | Yatırım: ${p.yatirimBilgisi}";
    if (p is HalklaIliskilerUzmani) return "Medya İlişkileri: ${p.medyaIliskileri} | Kriz Yönetimi: ${p.krizYonetimi}";
    if (p is Avukat) return "Sözleşme Hukuku: ${p.sozlesmeHukuku} | Ceza Hukuku: ${p.cezaHukuku}";
    if (p is SosyalMedyaMenajeri) return "Etkileşim: ${p.etkilesimYetenegi} | Trend Takibi: ${p.trendTakibi}";
    return "";
  }

  Widget _getPersonelIcon(Personel p) { // DÜZELTİLDİ
    switch(p.rol) {
      case PersonelRolu.scout: return Icon(Icons.person_search, color: Theme.of(context).primaryColor);
      case PersonelRolu.finansDanismani: return const Icon(Icons.account_balance, color: Colors.green);
      case PersonelRolu.halklaIliskilerUzmani: return const Icon(Icons.campaign, color: Colors.purple);
      case PersonelRolu.avukat: return const Icon(Icons.gavel, color: Colors.brown);
      case PersonelRolu.sosyalMedyaMenajeri: return const Icon(Icons.alternate_email, color: Colors.blue);
    }
  }
}