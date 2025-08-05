import json
import random
import os

# --- VERİ HAVUZLARI (TÜM ÜLKELER EKLENDİ) ---

ad_havuzlari = {
    "Turkiye": ["Arda", "Kerem", "Emre", "Can", "Semih", "Barış", "Yusuf", "Mert", "Kaan", "Oğuzhan"],
    "Brezilya": ["Vinicius", "Rodrygo", "Endrick", "Vitor", "Savio", "Gabriel", "Lucas", "Felipe", "Joao", "Thiago"],
    "Fransa": ["Kylian", "Eduardo", "Warren", "Mathys", "Leny", "Hugo", "Antoine", "Olivier", "Jules", "Theo"],
    "Ingiltere": ["Jude", "Harry", "Declan", "Bukayo", "Phil", "Jack", "James", "Marcus", "Kyle", "John"],
    "Ispanya": ["Lamine", "Pedri", "Gavi", "Rodri", "Nico", "Dani", "Alvaro", "Ferran", "Sergio", "Marco"],
    "Almanya": ["Jamal", "Florian", "Kai", "Joshua", "Leroy", "Thomas", "Manuel", "Lars", "Sven", "Jurgen"],
    "Italya": ["Giovanni", "Marco", "Luca", "Andrea", "Alessandro", "Matteo", "Federico", "Nicolo", "Sandro", "Giorgio"],
    "Portekiz": ["Cristiano", "Bernardo", "Bruno", "Joao", "Rafael", "Diogo", "Ruben", "Nuno", "Ricardo", "Pepe"],
    "Arjantin": ["Leonel", "Lautaro", "Julian", "Enzo", "Alexis", "Angel", "Lisandro", "Emiliano", "Paulo", "Diego"],
    "Hollanda": ["Virgil", "Frenkie", "Cody", "Xavi", "Memphis", "Denzel", "Matthijs", "Wout", "Daley", "Steven"],
    "Belcika": ["Kevin", "Eden", "Romelu", "Thibaut", "Axel", "Dries", "Toby", "Jan"],
    "Hırvatistan": ["Luka", "Ivan", "Mateo", "Domagoj", "Andrej", "Marcelo", "Josko"],
    "Norveç": ["Erling", "Martin", "Alexander", "Sander", "Kristoffer", "Jens Petter"],
    "Polonya": ["Robert", "Piotr", "Wojciech", "Arkadiusz", "Jan", "Grzegorz"],
    "Isvec": ["Zlatan", "Alexander", "Victor", "Emil", "Dejan", "Robin"],
    "Fas": ["Hakim", "Achraf", "Yassine", "Sofyan", "Youssef", "Adil"],
    "Güney Kore": ["Heung-Min", "Min-Jae", "Hee-Chan", "Kang-In", "Ui-Jo", "Jae-Sung"],
    "Kanada": ["Alphonso", "Jonathan", "Cyle", "Stephen", "Atiba", "Milan"],
    "Danimarka": ["Christian", "Kasper", "Simon", "Pierre-Emile", "Rasmus", "Joachim"],
    "Mısır": ["Mohamed", "Trezeguet", "Ahmed", "Mahmoud", "Mostafa", "Ramadan"]
}

soyad_havuzlari = {
    "Turkiye": ["Güler", "Yılmaz", "Kaya", "Demir", "Çelik", "Şahin", "Aktürkoğlu", "Kılıçsoy", "Akgün", "Öztürk"],
    "Brezilya": ["Junior", "Silva", "Santos", "Felipe", "Roque", "Pereira", "Costa", "Lima", "Gomes", "Alves"],
    "Fransa": ["Mbappe", "Camavinga", "Zaire-Emery", "Hernandez", "Dubois", "Martin", "Bernard", "Robert", "Moreau", "Giroud"],
    "Ingiltere": ["Bellinger", "Kane", "Rice", "Saka", "Foden", "Grealish", "Walker", "Stones", "Smith", "Jones"],
    "Ispanya": ["Yamal", "Gonzalez", "Rodriguez", "Garcia", "Lopez", "Martinez", "Perez", "Sanchez", "Ramos", "Torres"],
    "Almanya": ["Musiala", "Wirtz", "Havertz", "Kimmich", "Müller", "Neuer", "Schmidt", "Wagner", "Becker", "Schulz"],
    "Italya": ["Donnarumma", "Barella", "Tonali", "Chiesa", "Rossi", "Ricci", "Romano", "Conti", "Gallo", "Ferrari"],
    "Portekiz": ["Ronaldo", "Silva", "Fernandes", "Felix", "Leao", "Dias", "Mendes", "Guerreiro", "Pereira", "Carvalho"],
    "Arjantin": ["Messi", "Martinez", "Alvarez", "Fernandez", "Mac Allister", "Di Maria", "Romero", "Dybala", "Paredes", "Gomez"],
    "Hollanda": ["van Dijk", "de Jong", "Gakpo", "Simons", "Depay", "de Ligt", "Dumfries", "Weghorst", "Blind", "Bergwijn"],
    "Belcika": ["De Bruyne", "Hazard", "Lukaku", "Courtois", "Witsel", "Mertens", "Alderweireld", "Vertonghen"],
    "Hırvatistan": ["Modric", "Rakitic", "Kovacic", "Vida", "Kramaric", "Brozovic", "Gvardiol"],
    "Norveç": ["Haaland", "Odegaard", "Sorloth", "Berge", "Ajer", "Hauge"],
    "Polonya": ["Lewandowski", "Zielinski", "Szczesny", "Milik", "Bednarek", "Krychowiak"],
    "Isvec": ["Ibrahimovic", "Isak", "Lindelof", "Forsberg", "Kulusevski", "Olsen"],
    "Fas": ["Ziyech", "Hakimi", "Bounou", "Amrabat", "En-Nesyri", "Taarabt"],
    "Güney Kore": ["Son", "Kim", "Hwang", "Lee", "Hwang", "Lee"],
    "Kanada": ["Davies", "David", "Larin", "Eustaquio", "Hutchinson", "Borjan"],
    "Danimarka": ["Eriksen", "Schmeichel", "Kjaer", "Hojbjerg", "Hojlund", "Andersen"],
    "Mısır": ["Salah", "Hassan", "Hegazi", "Hamed", "Mohamed", "Sobhi"]
}

mevki_yetenekleri = {
    "Forvet": ["Bitiricilik", "Hız", "Güç"],
    "Kanat": ["Hız", "Dribbling", "Orta Yapma"],
    "Orta Saha": ["Pas", "Dribbling", "Teknik"],
    "Defans": ["Müdahale", "Pozisyon Alma", "Güç"],
    "Kaleci": ["Kurtarış", "Refleks", "Pozisyon Alma"]
}

# --- KULÜP YÜKLEME FONKSİYONU ---
def load_clubs():
    try:
        with open(os.path.join('assets', 'kulupler.json'), 'r', encoding='utf-8') as f:
            all_clubs = json.load(f)
        
        tier_elite = [c for c in all_clubs if c['itibar'] >= 85]
        tier_buyuk = [c for c in all_clubs if 78 <= c['itibar'] < 85]
        tier_orta = [c for c in all_clubs if 65 <= c['itibar'] < 78]
        tier_alt = [c for c in all_clubs if c['itibar'] < 65]
        
        return tier_elite, tier_buyuk, tier_orta, tier_alt
    except FileNotFoundError:
        print("HATA: 'assets/kulupler.json' dosyası bulunamadı. Script'i projenin ana klasöründe çalıştırdığınızdan emin olun.")
        return [], [], [], []

# --- OYUNCU ÜRETME FONKSİYONU ---
def generate_player(archetype, clubs_by_tier):
    ulke = random.choice(archetype["ulkeler"])
    mevki = random.choice(archetype["mevkiler"])
    
    isim = f"{random.choice(ad_havuzlari[ulke])} {random.choice(soyad_havuzlari[ulke])}"
    
    min_yas, max_yas = archetype["yas_araligi"]
    yas = random.randint(min_yas, max_yas)
    
    min_guc, max_guc = archetype["guc_araligi"]
    guc_dagilimi = [random.randint(min_guc, max_guc) for _ in range(3)]
    
    yetenekler = mevki_yetenekleri[mevki]
    yetenek_skorlari = {yetenekler[i]: guc_dagilimi[i] for i in range(3)}

    min_pot, max_pot = archetype["potansiyel_araligi"]
    potansiyel = random.randint(min_pot, max_pot)
    
    kulup = None
    if random.random() > 0.15: # %85 ihtimalle bir kulübü var
        tier_key = random.choice(archetype["kulup_kati"])
        if clubs_by_tier[tier_key]:
             kulup = random.choice(clubs_by_tier[tier_key])["isim"]

    return {
        "isim": isim,
        "kulup": kulup,
        "yas": yas,
        "mevki": mevki,
        "ulke": ulke,
        "yetenekSkorlari": yetenek_skorlari,
        "potansiyel": potansiyel,
        "gorunurKarakter": archetype["karakterler"],
        "motivasyon": random.choice(archetype["motivasyonlar"])
    }

# --- ARKETİP TANIMLAMALARI ---
ARKETIPLER = {
    "dunya_yildizlari": {
        "sayi": 40, "yas_araligi": (26, 32), "guc_araligi": (85, 95), "potansiyel_araligi": (88, 96),
        "karakterler": ["Profesyonel", "Lider"], "motivasyonlar": ["Kupa", "Para"],
        "ulkeler": ["Brezilya", "Arjantin", "Portekiz", "Fransa", "Belcika", "Ingiltere", "Almanya"],
        "mevkiler": ["Forvet", "Orta Saha", "Kanat"], "kulup_kati": ["elite"]
    },
    "tecrubeli_liderler": {
        "sayi": 60, "yas_araligi": (33, 38), "guc_araligi": (75, 85), "potansiyel_araligi": (75, 86),
        "karakterler": ["Lider", "Sadik"], "motivasyonlar": ["Miras", "Sadakat"],
        "ulkeler": ["Italya", "Ispanya", "Turkiye", "Almanya", "Portekiz"],
        "mevkiler": ["Defans", "Orta Saha", "Kaleci"], "kulup_kati": ["buyuk", "orta"]
    },
    "wonderkidler": {
        "sayi": 80, "yas_araligi": (16, 19), "guc_araligi": (60, 75), "potansiyel_araligi": (88, 95),
        "karakterler": ["Hirsli"], "motivasyonlar": ["Gelisim"],
        "ulkeler": ["Turkiye", "Brezilya", "Fransa", "Almanya", "Ispanya", "Hollanda", "Arjantin", "Portekiz"],
        "mevkiler": ["Forvet", "Orta Saha", "Kanat", "Defans"], "kulup_kati": ["orta", "alt"]
    },
    "sorunlu_dahiler": {
        "sayi": 40, "yas_araligi": (23, 29), "guc_araligi": (80, 88), "potansiyel_araligi": (82, 89),
        "karakterler": ["Tembel", "Tartismaci"], "motivasyonlar": ["Para"],
        "ulkeler": ["Brezilya", "Fransa", "Hollanda", "Italya", "Portekiz", "Arjantin"],
        "mevkiler": ["Forvet", "Kanat", "Orta Saha"], "kulup_kati": ["elite", "buyuk", "orta"]
    },
    "sadik_kulup_adamlari": {
        "sayi": 60, "yas_araligi": (27, 32), "guc_araligi": (70, 80), "potansiyel_araligi": (70, 81),
        "karakterler": ["Sadik", "Caliskan"], "motivasyonlar": ["Sadakat"],
        "ulkeler": ["Ingiltere", "Turkiye", "Ispanya", "Italya", "Almanya"],
        "mevkiler": ["Defans", "Orta Saha", "Kaleci"], "kulup_kati": ["orta", "alt"]
    },
    "istikrarli_prolar": {
        "sayi": 120, "yas_araligi": (25, 30), "guc_araligi": (75, 82), "potansiyel_araligi": (76, 83),
        "karakterler": ["Profesyonel"], "motivasyonlar": ["Istikrar"],
        "ulkeler": list(ad_havuzlari.keys()),
        "mevkiler": ["Forvet", "Orta Saha", "Kanat", "Defans", "Kaleci"], "kulup_kati": ["buyuk", "orta"]
    },
    "gelisime_aciklar": {
        "sayi": 100, "yas_araligi": (20, 23), "guc_araligi": (68, 78), "potansiyel_araligi": (80, 87),
        "karakterler": [], "motivasyonlar": ["Gelisim", "Para"],
        "ulkeler": list(ad_havuzlari.keys()),
        "mevkiler": ["Forvet", "Orta Saha", "Kanat", "Defans"], "kulup_kati": ["orta", "alt"]
    }
}

# --- ANA SCRİPT ---
if __name__ == "__main__":
    elite, buyuk, orta, alt = load_clubs()
    
    if not any([elite, buyuk, orta, alt]):
        exit()

    clubs_by_tier = {
        "elite": elite,
        "buyuk": buyuk,
        "orta": orta,
        "alt": alt
    }

    all_players = []
    
    # Parodi oyuncuları ekle (null -> None DÜZELTMESİ)
    parody_players = [
      {"isim": "Cristiano Roldano", "kulup": None, "yas": 39, "mevki": "Forvet", "ulke": "Portekiz", "yetenekSkorlari": { "Bitiricilik": 95, "SutGucu": 92, "Güç": 85 }, "potansiyel": 95, "gorunurKarakter": ["Profesyonel", "Lider", "Hirsli"], "motivasyon": "Miras"},
      {"isim": "Leonel Mezzi", "kulup": None, "yas": 36, "mevki": "Forvet", "ulke": "Arjantin", "yetenekSkorlari": { "Dribbling": 96, "Teknik": 95, "Bitiricilik": 92 }, "potansiyel": 94, "gorunurKarakter": ["Lider"], "motivasyon": "Miras"},
      {"isim": "Zlatan Ibrahim", "kulup": None, "yas": 41, "mevki": "Forvet", "ulke": "Isvec", "yetenekSkorlari": { "Bitiricilik": 91, "Güç": 93, "Teknik": 88 }, "potansiyel": 90, "gorunurKarakter": ["Lider"], "motivasyon": "Miras"}
    ]
    all_players.extend(parody_players)

    for arketip_adi, kurallar in ARKETIPLER.items():
        print(f"{arketip_adi} için {kurallar['sayi']} oyuncu üretiliyor...")
        for _ in range(kurallar["sayi"]):
            yeni_oyuncu = generate_player(kurallar, clubs_by_tier)
            all_players.append(yeni_oyuncu)
    
    # Dosyaya yaz
    output_path = "oyuncular.json"
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(all_players, f, ensure_ascii=False, indent=2)

    print(f"\nİşlem tamamlandı! {len(all_players)} oyuncu '{output_path}' dosyasına yazıldı.")
    print("Bu dosyayı projenin 'assets' klasörüne taşıyabilirsiniz.")