import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

import 'dart:html' as html;
import 'firebase_options.dart';
import 'data/kelime_oyunu_sorulari.dart';
import 'iksir_kaynatma.dart';
import 'balon_patlatma.dart';
import 'zaman_algisi.dart';
import 'algi_yanilmasi.dart';
import 'web_homepage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FirebaseOptions ayarlar = DefaultFirebaseOptions.currentPlatform;

  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: ayarlar.apiKey,
      appId: ayarlar.appId,
      messagingSenderId: ayarlar.messagingSenderId,
      projectId: ayarlar.projectId,
      storageBucket: ayarlar.storageBucket,
      databaseURL: 'https://myvampirkoylu-default-rtdb.europe-west1.firebasedatabase.app',
    ),
  );

  runApp(VampirKoyluApp());
}

class VampirKoyluApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vampir Köylü',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.brown[800],
        scaffoldBackgroundColor: Color(0xFF1F1109),
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Georgia'),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF8B0000), foregroundColor: Colors.amber[100]),
        ),
      ),
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            // Ekran genişliği 800'den büyükse PC/Web (Geniş Ekran) tanıtım sayfası
            if (constraints.maxWidth >= 800) {
              return WebHomePage();
            }
            // Dar ekran ise asıl oyunu göster
            return child!;
          },
        );
      },
      home: GirisEkrani(),
    );
  }
}

// ==========================================
// 1. GİRİŞ EKRANI
// ==========================================
class GirisEkrani extends StatefulWidget {
  @override
  _GirisEkraniState createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final TextEditingController _isimController = TextEditingController();
  bool _yukleniyor = true;
  String _secilenCinsiyet = 'erkek';

  @override
  void initState() {
    super.initState();
    _gecmisOturumuKontrolEt();
  }

  Future<void> _gecmisOturumuKontrolEt() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? kayitliIsim = prefs.getString('oyuncu_ismi');
    String? kayitliUid = prefs.getString('oyuncu_uid');
    String? kayitliCinsiyet = prefs.getString('oyuncu_cinsiyet');

    if (kayitliIsim != null && kayitliUid != null && kayitliCinsiyet != null) {
      _lobiyeGit(kayitliIsim, kayitliUid, kayitliCinsiyet);
    } else {
      if (kayitliIsim != null) {
        _isimController.text = kayitliIsim;
      }
      setState(() => _yukleniyor = false);
    }
  }

  Future<void> _oyunaGir() async {
    String isim = _isimController.text.trim();
    if (isim.isEmpty) return;
    setState(() => _yukleniyor = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInAnonymously();
      String uid = userCredential.user!.uid;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('oyuncu_ismi', isim);
      await prefs.setString('oyuncu_uid', uid);
      await prefs.setString('oyuncu_cinsiyet', _secilenCinsiyet);

      _lobiyeGit(isim, uid, _secilenCinsiyet);
    } catch (e) {
      setState(() => _yukleniyor = false);
    }
  }

  void _lobiyeGit(String isim, String uid, String cinsiyet) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LobiEkrani(benimIsmim: isim, benimUid: uid, benimCinsiyetim: cinsiyet)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_yukleniyor)
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.amber[700])),
      );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/homepage.png'),
            fit: BoxFit.cover,
            colorFilter: const ColorFilter.mode(Colors.black54, BlendMode.darken),
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.castle, size: 90, color: Colors.amber[700]),
                  SizedBox(height: 16),
                  Text(
                    "KARANLIK\nKASABA",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.amber[300],
                      letterSpacing: 6,
                      height: 1.3,
                      shadows: [Shadow(color: Colors.black, blurRadius: 10, offset: Offset(3, 3))],
                    ),
                  ),
                  SizedBox(height: 40),
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Color(0xFF2C1E16).withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Color(0xFF8B5A2B), width: 2),
                      boxShadow: [BoxShadow(color: Colors.black87, blurRadius: 20, spreadRadius: 5)],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _isimController,
                          style: TextStyle(color: Colors.amber[100], fontSize: 20),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: "İsmini Kazı...",
                            hintStyle: TextStyle(color: Colors.brown[400], fontStyle: FontStyle.italic),
                            filled: true,
                            fillColor: Color(0xFF1A0F08),
                            prefixIcon: Icon(Icons.history_edu, color: Colors.brown[300]),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.amber.shade700, width: 2),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _secilenCinsiyet = 'erkek'),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _secilenCinsiyet == 'erkek' ? Colors.blue[900] : Color(0xFF1A0F08),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _secilenCinsiyet == 'erkek' ? Colors.blue[300]! : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(Icons.male, color: _secilenCinsiyet == 'erkek' ? Colors.white : Colors.grey),
                                      Text(
                                        "Erkek",
                                        style: TextStyle(
                                          color: _secilenCinsiyet == 'erkek' ? Colors.white : Colors.grey,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _secilenCinsiyet = 'kadin'),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _secilenCinsiyet == 'kadin' ? Colors.pink[900] : Color(0xFF1A0F08),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _secilenCinsiyet == 'kadin' ? Colors.pink[300]! : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.female,
                                        color: _secilenCinsiyet == 'kadin' ? Colors.white : Colors.grey,
                                      ),
                                      Text(
                                        "Kadın",
                                        style: TextStyle(
                                          color: _secilenCinsiyet == 'kadin' ? Colors.white : Colors.grey,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF800000),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: _oyunaGir,
                            child: Text(
                              "KASABAYA GİR",
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2.0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. LOBİ EKRANI
// ==========================================
class LobiEkrani extends StatefulWidget {
  final String benimIsmim;
  final String benimUid;
  final String benimCinsiyetim;

  LobiEkrani({required this.benimIsmim, required this.benimUid, required this.benimCinsiyetim});

  @override
  _LobiEkraniState createState() => _LobiEkraniState();
}

class _LobiEkraniState extends State<LobiEkrani> {
  final TextEditingController _kodController = TextEditingController();
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  bool _islemYapiliyor = false;

  Future<void> _odaKur() async {
    setState(() => _islemYapiliyor = true);
    String yeniOdaKodu = (1000 + Random().nextInt(9000)).toString();

    await _db.child('odalar/$yeniOdaKodu').set({
      'durum': 'bekleme',
      'kurucu_id': widget.benimUid,
      'oyuncular': {
        widget.benimUid: {
          'isim': widget.benimIsmim,
          'yasiyor_mu': true,
          'rol': '',
          'cinsiyet': widget.benimCinsiyetim,
          'hazir': false,
          'masum_oldurme_sayaci': 0, // FIX: başlangıçta açıkça 0
        },
      },
      'ayarlar': {
        'vampir_sayisi': 1,
        'sifaci_sayisi': 1,
        'soytari_sayisi': 0,
        'avci_sayisi': 0,
        'gozcu_sayisi': 0,
        'oylar_gizli': false,
        'shield_kazana': false,
        'shield_alinacak_kisi_sayisi': 1,
        'masum_kani_tutut': false,
      },
    });
    _odayaGit(yeniOdaKodu, true);
  }

  // FIX: _odayaKatil — hem yeni hem eski oyuncularda masum_oldurme_sayaci sıfırlanıyor
  Future<void> _odayaKatil() async {
    String girilenKod = _kodController.text.trim();
    if (girilenKod.length != 4) return;
    setState(() => _islemYapiliyor = true);

    DataSnapshot snapshot = await _db.child('odalar/$girilenKod').get();
    if (snapshot.exists) {
      Map odaVerisi = snapshot.value as Map;
      bool kurucuMuyum = odaVerisi['kurucu_id'] == widget.benimUid;
      Map oyuncular = odaVerisi['oyuncular'] ?? {};
      String durum = odaVerisi['durum'] ?? 'bekliyor';
      bool oyunBekliyor = durum == 'bekliyor';

      if (oyuncular.containsKey(widget.benimUid)) {
        // Eski oyuncu geri dönüyor — sayacı sıfırla (önceki oyundan kalmasın)
        await _db.child('odalar/$girilenKod/oyuncular/${widget.benimUid}').update({
          'isim': widget.benimIsmim,
          'cinsiyet': widget.benimCinsiyetim,
          'masum_oldurme_sayaci': 0, // FIX: kritik sıfırlama
          if (oyunBekliyor) 'hazir': false,
        });
      } else {
        // Yeni oyuncu
        await _db.child('odalar/$girilenKod/oyuncular/${widget.benimUid}').set({
          'isim': widget.benimIsmim,
          'yasiyor_mu': oyunBekliyor,
          'oyunda_mi': oyunBekliyor,
          'rol': '',
          'cinsiyet': widget.benimCinsiyetim,
          'hazir': false,
          'masum_oldurme_sayaci': 0,
        });
      }

      _odayaGit(girilenKod, kurucuMuyum);
    } else {
      setState(() => _islemYapiliyor = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Oda bulunamadı!")));
    }
  }

  void _odayaGit(String odaKodu, bool benKurucuMuyum) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OdaEkrani(odaKodu: odaKodu, benimUid: widget.benimUid, benKurucuMuyum: benKurucuMuyum),
      ),
    );
  }

  Future<void> _guncelleVeYenile() async {
    try {
      if (html.window.navigator.serviceWorker != null) {
        final registrations = await html.window.navigator.serviceWorker!.getRegistrations();
        for (var registration in registrations) {
          await registration.unregister();
        }
      }
      if (html.window.caches != null) {
        final cacheNames = await html.window.caches!.keys();
        for (var cacheName in cacheNames) {
          await html.window.caches!.delete(cacheName);
        }
      }
      html.window.location.reload();
    } catch (e) {
      html.window.location.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "Han: ${widget.benimIsmim}",
          style: TextStyle(color: Colors.amber[200], fontSize: 24, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.amber[200]),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.amber[200]),
            tooltip: "Güncellemeleri Yükle",
            onPressed: _guncelleVeYenile,
          ),
          IconButton(
            icon: Icon(Icons.manage_accounts, color: Colors.amber[200]),
            tooltip: "Profili Düzenle (Çıkış)",
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => GirisEkrani()));
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF3A1F0D), Color(0xFF120904), Colors.black],
            center: Alignment.center,
            radius: 1.2,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child:
                  _islemYapiliyor
                      ? CircularProgressIndicator(color: Colors.amber[700])
                      : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 65,
                            child: ElevatedButton.icon(
                              icon: Icon(Icons.add_business, size: 28),
                              label: Text(
                                "YENİ KASABA KUR",
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF800000),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: Color(0xFF8B5A2B), width: 1),
                                ),
                                elevation: 8,
                              ),
                              onPressed: _odaKur,
                            ),
                          ),
                          SizedBox(height: 40),
                          Row(
                            children: [
                              Expanded(child: Divider(color: Colors.brown[700], thickness: 1.5)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  "VEYA YOLCULUK ET",
                                  style: TextStyle(
                                    color: Colors.brown[300],
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider(color: Colors.brown[700], thickness: 1.5)),
                            ],
                          ),
                          SizedBox(height: 40),
                          Container(
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Color(0xFF2C1E16).withOpacity(0.85),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Color(0xFF8B5A2B), width: 2),
                            ),
                            child: Column(
                              children: [
                                Text("Komşu Kasabaya Katıl", style: TextStyle(color: Colors.amber[200], fontSize: 18)),
                                SizedBox(height: 16),
                                TextField(
                                  controller: _kodController,
                                  keyboardType: TextInputType.number,
                                  maxLength: 4,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.amber[100],
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 16,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "1234",
                                    hintStyle: TextStyle(color: Colors.brown[600], letterSpacing: 16),
                                    counterText: "",
                                    filled: true,
                                    fillColor: Color(0xFF1A0F08),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(color: Colors.amber.shade700, width: 2),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton.icon(
                                    icon: Icon(Icons.directions_walk, size: 24),
                                    label: Text(
                                      "YOLA ÇIK",
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFF1A0F08),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(color: Colors.brown[700]!, width: 1.5),
                                      ),
                                    ),
                                    onPressed: _odayaKatil,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. ODA / OYUN EKRANI
// ==========================================
class OdaEkrani extends StatefulWidget {
  final String odaKodu;
  final String benimUid;
  final bool benKurucuMuyum;

  OdaEkrani({required this.odaKodu, required this.benimUid, required this.benKurucuMuyum});

  @override
  _OdaEkraniState createState() => _OdaEkraniState();
}

class _OdaEkraniState extends State<OdaEkrani> {
  late DatabaseReference _odaRef;

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _sesAcikMi = true;
  String _sonCaldigimSarki = '';
  String _sonDurum = '';

  final ValueNotifier<String> _shieldUserInputNotifier = ValueNotifier('');
  final ValueNotifier<int?> _shieldKazimaSecilenIndexNotifier = ValueNotifier(null);

  // Race condition önleyici: oylama bitirme fonksiyonu sadece 1 kez çalışsın
  bool _oylamaBitiriliyor = false;

  @override
  void initState() {
    super.initState();
    _odaRef = FirebaseDatabase.instance.ref('odalar/${widget.odaKodu}');
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _muzikYonetimi(String durum) async {
    if (!widget.benKurucuMuyum || !_sesAcikMi) return;

    String calinacakSarki = '';
    bool dongu = true;

    if (durum == 'bekleme' || durum == 'rol_gosterimi')
      calinacakSarki = 'lobi.mp3';
    else if (durum == 'gunduz')
      calinacakSarki = 'gunduz.mp3';
    else if (durum == 'oylama')
      calinacakSarki = 'oylama.mp3';
    else if (durum == 'gece')
      calinacakSarki = 'gece.mp3';
    else if (durum == 'sabah_olum_raporu' || durum == 'aksam_olum_raporu') {
      calinacakSarki = 'rapor.mp3';
      dongu = false;
    } else if (durum == 'oyun_bitti') {
      calinacakSarki = 'oyun_bitti.mp3';
      dongu = false;
    }

    if (calinacakSarki != _sonCaldigimSarki && calinacakSarki.isNotEmpty) {
      _sonCaldigimSarki = calinacakSarki;
      try {
        _audioPlayer.setReleaseMode(dongu ? ReleaseMode.loop : ReleaseMode.stop);
        await _audioPlayer.play(AssetSource('audio/$calinacakSarki'));
      } catch (e) {
        print("Müzik dosyası eksik, es geçildi: $calinacakSarki");
      }
    }
  }

  void _sesiAcKapat() {
    setState(() {
      _sesAcikMi = !_sesAcikMi;
      if (!_sesAcikMi) {
        _audioPlayer.stop();
        _sonCaldigimSarki = '';
      } else {
        _muzikYonetimi(_sonDurum);
      }
    });
  }

  Future<void> _guncelleVeYenile() async {
    try {
      if (html.window.navigator.serviceWorker != null) {
        final registrations = await html.window.navigator.serviceWorker!.getRegistrations();
        for (var registration in registrations) {
          await registration.unregister();
        }
      }
      if (html.window.caches != null) {
        final cacheNames = await html.window.caches!.keys();
        for (var cacheName in cacheNames) {
          await html.window.caches!.delete(cacheName);
        }
      }
      html.window.location.reload();
    } catch (e) {
      html.window.location.reload();
    }
  }

  Map<String, dynamic> _hesaplama_sorusu_olustur() {
    Random r = Random();
    late int dogru_cevap;
    late String soru_metni;
    int islem = r.nextInt(3);

    if (islem == 0) {
      dogru_cevap = r.nextInt(89) + 11;
      int sayi1 = r.nextInt(dogru_cevap - 1) + 1;
      int sayi2 = dogru_cevap - sayi1;
      soru_metni = '$sayi1 + $sayi2 = ?';
    } else if (islem == 1) {
      dogru_cevap = r.nextInt(89) + 11;
      int sayi1 = dogru_cevap + r.nextInt(40) + 10;
      int sayi2 = sayi1 - dogru_cevap;
      soru_metni = '$sayi1 - $sayi2 = ?';
    } else {
      int sayi1 = r.nextInt(8) + 2;
      int sayi2 = r.nextInt(8) + 2;
      dogru_cevap = sayi1 * sayi2;
      while (dogru_cevap < 11 || dogru_cevap > 99) {
        sayi1 = r.nextInt(8) + 2;
        sayi2 = r.nextInt(8) + 2;
        dogru_cevap = sayi1 * sayi2;
      }
      soru_metni = '$sayi1 × $sayi2 = ?';
    }

    return {'soru': soru_metni, 'dogru_cevap': dogru_cevap};
  }

  // ==================== SHIELD KAZIMA OYUN UI ====================
  Widget _buildShieldKazimaOyunuEkrani(Map shieldOyunu, String benimUid) {
    List<String> secenekler = [];
    if (shieldOyunu['secenekler'] is List) {
      secenekler = List<String>.from(shieldOyunu['secenekler']);
    }

    int kalanSaniye = 7;
    if (shieldOyunu['basladi_zaman'] != null) {
      int baslangic = shieldOyunu['basladi_zaman'] as int;
      int gecen = ((DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000).clamp(0, 7);
      kalanSaniye = 7 - gecen;
    }

    return ValueListenableBuilder<int?>(
      valueListenable: _shieldKazimaSecilenIndexNotifier,
      builder: (context, secilenIndex, _) {
        return Center(
          child: SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '⚡ GİZEMLİ KAZI ⚡',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyan[400]),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFF1A0F08),
                      border: Border.all(color: Colors.cyan[400]!, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          shieldOyunu['soru'] ?? '',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.amber[300]),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Kalan: $kalanSaniye sn',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: kalanSaniye > 2 ? Colors.green[300] : Colors.red[300],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Kutuları kazıyarak (sürükleyerek) şıkları bul ve onayla!',
                    style: TextStyle(fontSize: 14, color: Colors.cyan[300]),
                  ),
                  SizedBox(height: 16),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: secenekler.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      String harf = String.fromCharCode(65 + i);

                      bool isSelected = (secilenIndex == i);

                      return ScratchOptionCard(
                        text: secenekler[i],
                        label: harf,
                        isSelected: isSelected,
                        confirmed: false,
                        isCorrect: false,
                        isWrong: false,
                        onSelected: () {
                          _shieldKazimaSecilenIndexNotifier.value = i;
                        },
                      );
                    },
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed:
                        secilenIndex != null
                            ? () async {
                              await _odaRef.child('shield_oyunu/cevaplar/$benimUid').set({
                                'oyuncu_adi': 'Oyuncu',
                                'secilen_index': secilenIndex,
                                'zaman': ServerValue.timestamp,
                              });
                              _shieldKazimaSecilenIndexNotifier.value = null; // reset
                            }
                            : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    ),
                    child: Text(
                      'Seçimi Onayla',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==================== SHIELD OYUN SEÇİM UI ====================
  Widget _buildShieldOyunSecimEkrani(Map shieldOyunuSecim, String benimUid, Map ayarlar) {
    List<Map<String, dynamic>> oyunlar = [
      {'no': 0, 'isim': '🧮 HESAPLAMA', 'aciklama': 'Matematiksel\nİşlemleri Çöz', 'renk': Colors.blue[700]},
      {'no': 1, 'isim': '🎯 GİZEMLİ KAZI', 'aciklama': 'Boyayı Kazı\nDüzgün Şıkkı Bul', 'renk': Colors.purple[700]},
      {'no': 2, 'isim': '🎈 BALON PATLATMA', 'aciklama': 'Balonları Patlat\nEn Çok Puanı Al', 'renk': Colors.red[700]},
      {'no': 4, 'isim': '⏱️ ZAMAN ALGISI', 'aciklama': '5 Saniyeyi\nTam Tuttur', 'renk': Colors.teal[700]},
      {'no': 5, 'isim': '🧠 ALGI YANILMASI', 'aciklama': 'Rengi Bil,\nCezaları Yeme', 'renk': Colors.deepPurple[700]},
    ];

    int kalanSaniye = 30;
    if (shieldOyunuSecim['basladi_zaman'] != null) {
      int baslangic = shieldOyunuSecim['basladi_zaman'] as int;
      int gecen = ((DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000).clamp(0, 30);
      kalanSaniye = 30 - gecen;
    }

    if (!widget.benKurucuMuyum)
      return Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.hourglass_empty, size: 80, color: Colors.orange[300]),
                SizedBox(height: 20),
                Text(
                  'ODA KURUCUSU OYUN SEÇİYOR',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange[300]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                Text('Seçilebilecek oyun türleri', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
                SizedBox(height: 16),
                for (int i = 0; i < oyunlar.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var oyun in oyunlar.sublist(i, (i + 2 > oyunlar.length) ? oyunlar.length : i + 2))
                          Expanded(
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 6),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: oyun['renk'],
                                border: Border.all(color: Colors.white30, width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    oyun['isim'],
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    oyun['aciklama'],
                                    style: TextStyle(fontSize: 11, color: Colors.white70, height: 1.3),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                SizedBox(height: 8),
                Text('Lütfen bekleyin...', style: TextStyle(fontSize: 16, color: Colors.white)),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Color(0xFF1A0F08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange[300]!, width: 2),
                  ),
                  child: Text(
                    'Kalan Süre: $kalanSaniye sn',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kalanSaniye > 5 ? Colors.orange[300] : Colors.red[300],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '⚡ SHIELD OYUN SEÇİN ⚡',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.amber[300]),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text('Bir oyun seçin (Sadece Kurucu)', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFF1A0F08),
                  border: Border.all(color: Colors.cyan[400]!, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Kalan Zaman: $kalanSaniye sn',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kalanSaniye > 5 ? Colors.green[300] : Colors.red[300],
                  ),
                ),
              ),
              SizedBox(height: 24),
              // 2x2 Grid
              for (int i = 0; i < oyunlar.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (var oyun in oyunlar.sublist(i, (i + 2 > oyunlar.length) ? oyunlar.length : i + 2))
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              await _odaRef.child('shield_oyun_secim/kurucu_secimi').set(oyun['no']);
                            },
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 6),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: oyun['renk'],
                                border: Border.all(color: Colors.white30, width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    oyun['isim'],
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    oyun['aciklama'],
                                    style: TextStyle(fontSize: 11, color: Colors.white70, height: 1.3),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              SizedBox(height: 16),
              Text(
                'Oyun Seçimine Karar Verirken Diğer Oyunculara Sormayı Unutmayın!',
                style: TextStyle(fontSize: 12, color: Colors.grey[500], fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shield_oyunu_sec(Map oyuncular, Map ayarlar) async {
    if (!(ayarlar['shield_kazana'] ?? false)) {
      await Future.delayed(Duration(seconds: 1));
      await _asamayaGec('gece');
      return;
    }

    if (!widget.benKurucuMuyum) return;

    List<String> canli_oyuncular =
        oyuncular.entries
            .where((e) => e.value['oyunda_mi'] != false && e.value['yasiyor_mu'] == true)
            .map((e) => e.key.toString())
            .toList();

    if (canli_oyuncular.isEmpty) {
      await _asamayaGec('gece');
      return;
    }

    // Seçim ekranını başlat
    await _odaRef.child('shield_oyun_secim').set({'basladi': true, 'basladi_zaman': ServerValue.timestamp});

    int secilenOyun = -1;

    // Kurucu modu: Kurucu kurucu_secimi'ni verene kadar bekle
    bool kurucuSecti = false;
    var secimSub = _odaRef.child('shield_oyun_secim/kurucu_secimi').onValue.listen((event) {
      if (event.snapshot.value != null) {
        secilenOyun = int.parse(event.snapshot.value.toString());
        kurucuSecti = true;
      }
    });

    // Maksimum 30 saniye bekler veya seçilene kadar
    int bekleme = 0;
    while (!kurucuSecti && bekleme < 300) {
      await Future.delayed(Duration(milliseconds: 100));
      bekleme++;
    }
    secimSub.cancel();
    if (secilenOyun == -1) secilenOyun = 0; // Zaman aşımı olursa 0 (Kalkülasion) başlat

    // Seçim ekranını temizle
    await _odaRef.child('shield_oyun_secim').remove();

    print("SEÇİLEN OYUN: $secilenOyun");

    if (secilenOyun == 0) {
      await _shield_hesaplama_oyunu_baslat(oyuncular, ayarlar);
    } else if (secilenOyun == 1) {
      await _shield_kazima_oyunu_baslat(oyuncular, ayarlar);
    } else if (secilenOyun == 2) {
      await _shield_balon_oyunu_baslat(oyuncular, ayarlar);
    } else if (secilenOyun == 3) {
      await _shield_iksir_oyunu_baslat(oyuncular, ayarlar);
    } else if (secilenOyun == 4) {
      await _shield_zaman_algisi_oyunu_baslat(oyuncular, ayarlar);
    } else if (secilenOyun == 5) {
      await _shield_algi_yanilmasi_oyunu_baslat(oyuncular, ayarlar);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("🚀 Bu oyun yakında gelecek!"), duration: Duration(seconds: 3)));
      await _asamayaGec('gece');
    }
  }

  // ==================== SHIELD HESAPLAMA OYUNU ====================

  // ==================== SHIELD BALON PATLATMA OYUNU ====================
  Future<void> _shield_balon_oyunu_baslat(Map oyuncular, Map ayarlar) async {
    if (!widget.benKurucuMuyum) return;

    Map<String, dynamic> shieldSifirla = {};
    oyuncular.forEach((uid, data) {
      if ((data['yasiyor_mu'] ?? false) && (data['oyunda_mi'] ?? false)) {
        shieldSifirla['oyuncular/$uid/shield_var'] = false;
        shieldSifirla['oyuncular/$uid/shield_kazandi'] = false;
      }
    });
    if (shieldSifirla.isNotEmpty) {
      await _odaRef.update(shieldSifirla);
    }

    await _odaRef.child('shield_oyunu').set({
      'tip': 'balon',
      'basladi': true,
      'basladi_zaman': ServerValue.timestamp,
      'cevaplar': {},
    });

    // Oyun 10 saniye sürüyor + 3 saniye buffer ve veri senkronizasyonu için
    await Future.delayed(Duration(seconds: 13));

    var cevap_snapshot = await _odaRef.child('shield_oyunu/cevaplar').get();
    Map cevaplar = cevap_snapshot.value as Map? ?? {};

    List<Map<String, dynamic>> puanListesi = [];
    cevaplar.forEach((uid, veri) {
      if (veri is Map && veri['puan'] != null) {
        puanListesi.add({'uid': uid, 'puan': veri['puan'] ?? 0, 'zaman': veri['zaman'] ?? 0});
      }
    });

    // Puana göre büyükten küçüğe sırala. Puan eşitse zaman damgasına (zamanı daha önce olan - daha hızlı) bak.
    puanListesi.sort((a, b) {
      int puanComparison = (b['puan'] as num).compareTo(a['puan'] as num);
      if (puanComparison == 0) {
        return (a['zaman'] as num).compareTo(b['zaman'] as num);
      }
      return puanComparison;
    });

    int shield_sayisi = 1;
    var ayarSayisi = ayarlar['shield_alinacak_kisi_sayisi'];
    if (ayarSayisi != null) {
      if (ayarSayisi is num)
        shield_sayisi = ayarSayisi.toInt();
      else if (ayarSayisi is String)
        shield_sayisi = int.tryParse(ayarSayisi) ?? 1;
    }

    List<String> final_kazananlar = puanListesi.take(shield_sayisi).map((e) => e['uid'] as String).toList();

    Map<String, dynamic> guncellemeler = {};

    if (final_kazananlar.isNotEmpty) {
      Map<String, bool> obj = {};
      for (var w in final_kazananlar) {
        obj[w] = true;
        guncellemeler['oyuncular/$w/shield_var'] = true;
        guncellemeler['oyuncular/$w/shield_kazandi'] = true;
      }
      guncellemeler['shield_kazananlar'] = obj;
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 4));

    await _odaRef.child('shield_oyunu').remove();
    await _odaRef.child('shield_kazananlar').remove();

    await _asamayaGec('gece');
  }

  // ==================== SHIELD ZAMAN ALGISI OYUNU ====================
  Future<void> _shield_zaman_algisi_oyunu_baslat(Map oyuncular, Map ayarlar) async {
    if (!widget.benKurucuMuyum) return;

    Map<String, dynamic> shieldSifirla = {};
    oyuncular.forEach((uid, data) {
      if ((data['yasiyor_mu'] ?? false) && (data['oyunda_mi'] ?? false)) {
        shieldSifirla['oyuncular/$uid/shield_var'] = false;
        shieldSifirla['oyuncular/$uid/shield_kazandi'] = false;
      }
    });
    if (shieldSifirla.isNotEmpty) {
      await _odaRef.update(shieldSifirla);
    }

    await _odaRef.child('shield_oyunu').set({
      'tip': 'zaman_algisi',
      'basladi': true,
      'basladi_zaman': ServerValue.timestamp,
      'cevaplar': {},
    });

    // Oyun 5 saniye hedef, oyuncunun tepkisi vs. derken maksimum 15 saniye bekleyelim
    await Future.delayed(Duration(seconds: 15));

    var cevap_snapshot = await _odaRef.child('shield_oyunu/cevaplar').get();
    Map cevaplar = cevap_snapshot.value as Map? ?? {};

    List<Map<String, dynamic>> puanListesi = [];
    cevaplar.forEach((uid, veri) {
      if (veri is Map && veri['fark_ms'] != null) {
        // fark_ms milisaniye cinsinden mutlak fark. Ne kadar küçükse o kadar iyi.
        puanListesi.add({'uid': uid, 'fark_ms': veri['fark_ms'], 'zaman': veri['zaman'] ?? 0});
      }
    });

    // Farka göre küçükten büyüğe sırala. Fark eşitse zaman damgasına bak (daha önce yapan kazanır).
    puanListesi.sort((a, b) {
      int farkComparison = (a['fark_ms'] as num).compareTo(b['fark_ms'] as num);
      if (farkComparison == 0) {
        return (a['zaman'] as num).compareTo(b['zaman'] as num);
      }
      return farkComparison;
    });

    int shield_sayisi = 1;
    var ayarSayisi = ayarlar['shield_alinacak_kisi_sayisi'];
    if (ayarSayisi != null) {
      if (ayarSayisi is num)
        shield_sayisi = ayarSayisi.toInt();
      else if (ayarSayisi is String)
        shield_sayisi = int.tryParse(ayarSayisi) ?? 1;
    }

    List<String> final_kazananlar = puanListesi.take(shield_sayisi).map((e) => e['uid'] as String).toList();

    Map<String, dynamic> guncellemeler = {};

    if (final_kazananlar.isNotEmpty) {
      Map<String, bool> obj = {};
      for (var w in final_kazananlar) {
        obj[w] = true;
        guncellemeler['oyuncular/$w/shield_var'] = true;
        guncellemeler['oyuncular/$w/shield_kazandi'] = true;
      }
      guncellemeler['shield_kazananlar'] = obj;
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 4));

    await _odaRef.child('shield_oyunu').remove();
    await _odaRef.child('shield_kazananlar').remove();

    await _asamayaGec('gece');
  }

  // ==================== SHIELD ALGI YANILMASI OYUNU ====================
  Future<void> _shield_algi_yanilmasi_oyunu_baslat(Map oyuncular, Map ayarlar) async {
    if (!widget.benKurucuMuyum) return;

    Map<String, dynamic> shieldSifirla = {};
    oyuncular.forEach((uid, data) {
      if ((data['yasiyor_mu'] ?? false) && (data['oyunda_mi'] ?? false)) {
        shieldSifirla['oyuncular/$uid/shield_var'] = false;
        shieldSifirla['oyuncular/$uid/shield_kazandi'] = false;
      }
    });
    if (shieldSifirla.isNotEmpty) {
      await _odaRef.update(shieldSifirla);
    }

    await _odaRef.child('shield_oyunu').set({
      'tip': 'algi_yanilmasi',
      'basladi': true,
      'basladi_zaman': ServerValue.timestamp,
      'cevaplar': {},
    });

    // Oyun 5 soru, tahmini 10-15 saniye sürer. 25 saniye bekleyelim
    await Future.delayed(Duration(seconds: 25));

    var cevap_snapshot = await _odaRef.child('shield_oyunu/cevaplar').get();
    Map cevaplar = cevap_snapshot.value as Map? ?? {};

    List<Map<String, dynamic>> puanListesi = [];
    cevaplar.forEach((uid, veri) {
      if (veri is Map && veri['toplam_sure_ms'] != null) {
        // toplam_sure_ms milisaniye cinsinden. Ne kadar küçükse o kadar hızlı.
        puanListesi.add({'uid': uid, 'toplam_sure_ms': veri['toplam_sure_ms'], 'zaman': veri['zaman'] ?? 0});
      }
    });

    // Süreye göre küçükten büyüğe sırala (en hızlı bitiren birinci). Süre eşitse zaman damgasına bak.
    puanListesi.sort((a, b) {
      int sureComparison = (a['toplam_sure_ms'] as num).compareTo(b['toplam_sure_ms'] as num);
      if (sureComparison == 0) {
        return (a['zaman'] as num).compareTo(b['zaman'] as num);
      }
      return sureComparison;
    });

    int shield_sayisi = 1;
    var ayarSayisi = ayarlar['shield_alinacak_kisi_sayisi'];
    if (ayarSayisi != null) {
      if (ayarSayisi is num)
        shield_sayisi = ayarSayisi.toInt();
      else if (ayarSayisi is String)
        shield_sayisi = int.tryParse(ayarSayisi) ?? 1;
    }

    List<String> final_kazananlar = puanListesi.take(shield_sayisi).map((e) => e['uid'] as String).toList();

    Map<String, dynamic> guncellemeler = {};

    if (final_kazananlar.isNotEmpty) {
      Map<String, bool> obj = {};
      for (var w in final_kazananlar) {
        obj[w] = true;
        guncellemeler['oyuncular/$w/shield_var'] = true;
        guncellemeler['oyuncular/$w/shield_kazandi'] = true;
      }
      guncellemeler['shield_kazananlar'] = obj;
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 4));

    await _odaRef.child('shield_oyunu').remove();
    await _odaRef.child('shield_kazananlar').remove();

    await _asamayaGec('gece');
  }

  // ==================== SHIELD İKSİR OYUNU ====================
  Future<void> _shield_iksir_oyunu_baslat(Map oyuncular, Map ayarlar) async {
    if (!widget.benKurucuMuyum) return;

    Map<String, dynamic> shieldSifirla = {};
    oyuncular.forEach((uid, data) {
      if ((data['yasiyor_mu'] ?? false) && (data['oyunda_mi'] ?? false)) {
        shieldSifirla['oyuncular/$uid/shield_var'] = false;
        shieldSifirla['oyuncular/$uid/shield_kazandi'] = false;
      }
    });
    if (shieldSifirla.isNotEmpty) {
      await _odaRef.update(shieldSifirla);
    }

    await _odaRef.child('shield_oyunu').set({
      'tip': 'iksir',
      'basladi': true,
      'basladi_zaman': ServerValue.timestamp,
      'cevaplar': {},
    });

    // İksir oyunu 5 saniye sürüyor + 2 saniye buffer (gecikmeler için)
    await Future.delayed(Duration(seconds: 7));

    var cevap_snapshot = await _odaRef.child('shield_oyunu/cevaplar').get();
    Map cevaplar = cevap_snapshot.value as Map? ?? {};

    List<Map<String, dynamic>> dogruCevaplayanlar = [];
    cevaplar.forEach((uid, veri) {
      if (veri is Map && veri['dogru'] == true) {
        dogruCevaplayanlar.add({'uid': uid, 'zaman': veri['zaman'] ?? 0});
      }
    });

    dogruCevaplayanlar.sort((a, b) {
      num zA = (a['zaman'] is num) ? a['zaman'] : 0;
      num zB = (b['zaman'] is num) ? b['zaman'] : 0;
      return zA.compareTo(zB);
    });

    int shield_sayisi = 1;
    var ayarSayisi = ayarlar['shield_alinacak_kisi_sayisi'];
    if (ayarSayisi != null) {
      if (ayarSayisi is num) {
        shield_sayisi = ayarSayisi.toInt();
      } else if (ayarSayisi is String) {
        shield_sayisi = int.tryParse(ayarSayisi) ?? 1;
      }
    }

    List<String> final_kazananlar = dogruCevaplayanlar.take(shield_sayisi).map((e) => e['uid'] as String).toList();

    Map<String, dynamic> guncellemeler = {};

    if (final_kazananlar.isNotEmpty) {
      Map<String, bool> obj = {};
      for (var w in final_kazananlar) {
        obj[w] = true;
        guncellemeler['oyuncular/$w/shield_var'] = true;
        guncellemeler['oyuncular/$w/shield_kazandi'] = true;
      }
      guncellemeler['shield_kazananlar'] = obj;
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 4));

    await _odaRef.child('shield_oyunu').remove();
    await _odaRef.child('shield_kazananlar').remove();

    await _asamayaGec('gece');
  }

  Future<void> _shield_hesaplama_oyunu_baslat(Map oyuncular, Map ayarlar) async {
    if (!widget.benKurucuMuyum) return;

    Map soru = _hesaplama_sorusu_olustur();
    int dogru_cevap = soru['dogru_cevap'];

    var snapshot = await _odaRef.child('oyuncular').get();
    Map oyuncularData = snapshot.value as Map? ?? {};
    Map<String, dynamic> shieldSifirla = {};
    oyuncularData.forEach((uid, data) {
      if ((data['yasiyor_mu'] ?? false) && (data['oyunda_mi'] ?? false)) {
        shieldSifirla['oyuncular/$uid/shield_var'] = false;
        shieldSifirla['oyuncular/$uid/shield_kazandi'] = false;
      }
    });
    if (shieldSifirla.isNotEmpty) {
      await _odaRef.update(shieldSifirla);
    }

    await _odaRef.child('shield_oyunu').set({
      'soru': soru['soru'],
      'dogru_cevap': dogru_cevap,
      'tip': 'matematik',
      'basladi': true,
      'basladi_zaman': ServerValue.timestamp,
      'cevaplar': {},
    });

    await Future.delayed(Duration(seconds: 7));

    DataSnapshot cevap_snapshot = await _odaRef.child('shield_oyunu/cevaplar').get();
    Map cevaplar = cevap_snapshot.value as Map? ?? {};

    List<Map<String, dynamic>> dogruCevaplayanlar = [];
    cevaplar.forEach((uid, veri) {
      if (veri is Map && veri['cevap'] == dogru_cevap && veri['dogru'] == true) {
        dogruCevaplayanlar.add({'uid': uid, 'zaman': veri['zaman'] ?? 0});
      }
    });

    dogruCevaplayanlar.sort((a, b) {
      num zA = (a['zaman'] is num) ? a['zaman'] : 0;
      num zB = (b['zaman'] is num) ? b['zaman'] : 0;
      return zA.compareTo(zB);
    });

    int shield_sayisi = 1;
    var ayarSayisi = ayarlar['shield_alinacak_kisi_sayisi'];
    if (ayarSayisi != null) {
      if (ayarSayisi is num) {
        shield_sayisi = ayarSayisi.toInt();
      } else if (ayarSayisi is String) {
        shield_sayisi = int.tryParse(ayarSayisi) ?? 1;
      }
    }

    List<String> final_kazananlar = dogruCevaplayanlar.take(shield_sayisi).map((e) => e['uid'] as String).toList();

    Map<String, dynamic> guncellemeler = {};
    if (final_kazananlar.isNotEmpty) {
      Map<String, bool> kazananlarMap = {};
      for (String id in final_kazananlar) {
        guncellemeler['oyuncular/$id/shield_var'] = true;
        guncellemeler['oyuncular/$id/shield_kazandi'] = true;
        kazananlarMap[id] = true;
      }
      guncellemeler['shield_kazananlar'] = kazananlarMap;
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 5));

    await _odaRef.child('shield_kazananlar').remove();
    await _odaRef.child('shield_oyunu').remove();

    await _asamayaGec('gece');
  }

  // ==================== SHIELD KAZIMA OYUNU ====================
  Future<void> _shield_kazima_oyunu_baslat(Map oyuncular, Map ayarlar) async {
    if (!widget.benKurucuMuyum) return;

    // Kazıma oyun sorularını oluştur
    List<Map<String, dynamic>> sorular = List.from(KelimeOyunuSorulari.sorular);

    sorular.shuffle();
    Map soru = sorular[0]; // Rastgele soruyu başlat
    int dogru_index = soru['dogru_index'];

    var snapshot = await _odaRef.child('oyuncular').get();
    Map oyuncularData = snapshot.value as Map? ?? {};
    Map<String, dynamic> shieldSifirla = {};
    oyuncularData.forEach((uid, data) {
      if ((data['yasiyor_mu'] ?? false) && (data['oyunda_mi'] ?? false)) {
        shieldSifirla['oyuncular/$uid/shield_var'] = false;
        shieldSifirla['oyuncular/$uid/shield_kazandi'] = false;
      }
    });
    if (shieldSifirla.isNotEmpty) {
      await _odaRef.update(shieldSifirla);
    }

    await _odaRef.child('shield_oyunu').set({
      'soru': soru['soru'],
      'secenekler': soru['secenekler'],
      'dogru_index': dogru_index,
      'tip': 'kazima',
      'basladi': true,
      'basladi_zaman': ServerValue.timestamp,
      'cevaplar': {},
    });

    await Future.delayed(Duration(seconds: 7));

    DataSnapshot cevap_snapshot = await _odaRef.child('shield_oyunu/cevaplar').get();
    Map cevaplar = cevap_snapshot.value as Map? ?? {};

    List<Map<String, dynamic>> dogruCevaplayanlar = [];
    cevaplar.forEach((uid, veri) {
      if (veri is Map && veri['secilen_index'] == dogru_index) {
        dogruCevaplayanlar.add({'uid': uid, 'zaman': veri['zaman'] ?? 0});
      }
    });

    dogruCevaplayanlar.sort((a, b) {
      num zA = (a['zaman'] is num) ? a['zaman'] : 0;
      num zB = (b['zaman'] is num) ? b['zaman'] : 0;
      return zA.compareTo(zB);
    });

    int shield_sayisi = 1;
    var ayarSayisi = ayarlar['shield_alinacak_kisi_sayisi'];
    if (ayarSayisi != null) {
      if (ayarSayisi is num) {
        shield_sayisi = ayarSayisi.toInt();
      } else if (ayarSayisi is String) {
        shield_sayisi = int.tryParse(ayarSayisi) ?? 1;
      }
    }

    List<String> final_kazananlar = dogruCevaplayanlar.take(shield_sayisi).map((e) => e['uid'] as String).toList();

    Map<String, dynamic> guncellemeler = {};
    if (final_kazananlar.isNotEmpty) {
      Map<String, bool> kazananlarMap = {};
      for (String id in final_kazananlar) {
        guncellemeler['oyuncular/$id/shield_var'] = true;
        guncellemeler['oyuncular/$id/shield_kazandi'] = true;
        kazananlarMap[id] = true;
      }
      guncellemeler['shield_kazananlar'] = kazananlarMap;
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 5));

    await _odaRef.child('shield_kazananlar').remove();
    await _odaRef.child('shield_oyunu').remove();

    await _asamayaGec('gece');
  }

  Future<void> _shield_kazanma_oyunu_baslat(Map oyuncular, Map ayarlar) async {
    // Yeni seçim sistemi başlat
    await _shield_oyunu_sec(oyuncular, ayarlar);
  }

  void _ayarlariGuncelle(String ayarAdi, int degisim, Map mevcutAyarlar, int toplamOyuncu) {
    int mevcutDeger = mevcutAyarlar[ayarAdi] ?? 0;
    int yeniDeger = mevcutDeger + degisim;
    if (yeniDeger < 0) return;

    int toplamRolSayisi = 0;
    mevcutAyarlar.forEach((k, v) {
      if (k != ayarAdi && v is int) {
        toplamRolSayisi += v;
      }
    });

    if ((toplamRolSayisi + yeniDeger) >= toplamOyuncu) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Rol sayısı oyuncu sayısından fazla olamaz!")));
      return;
    }
    _odaRef.child('ayarlar').update({ayarAdi: yeniDeger});
  }

  void _ayarlariGoster(Map mevcutAyarlar) {
    bool oylarGizli = mevcutAyarlar['oylar_gizli'] ?? false;
    bool shieldKazana = mevcutAyarlar['shield_kazana'] ?? false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            bool masumKaniTutut = mevcutAyarlar['masum_kani_tutut'] ?? false;

            return AlertDialog(
              backgroundColor: Color(0xFF2C1E16),
              title: Text(
                'Oyun Ayarları',
                style: TextStyle(color: Colors.amber[300], fontSize: 22, fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFF1A0F08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color(0xFF8B5A2B), width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text('Oyları Gizle', style: TextStyle(color: Colors.amber[100], fontSize: 16)),
                          ),
                          Switch(
                            value: oylarGizli,
                            onChanged: (bool yeniDeger) {
                              setState(() {
                                oylarGizli = yeniDeger;
                              });
                              _odaRef.child('ayarlar').update({'oylar_gizli': yeniDeger});
                            },
                            activeColor: Colors.amber[700],
                            inactiveThumbColor: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      oylarGizli
                          ? '✓ Oyuncular oylama sırasında diğerlerinin oylarını göremeyecek'
                          : '✗ Oyuncular oylama sırasında diğerlerinin oylarını görebilecek',
                      style: TextStyle(
                        color: oylarGizli ? Colors.greenAccent : Colors.orange[300],
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    SizedBox(height: 20),
                    Divider(color: Colors.brown[700]),
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFF1A0F08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color(0xFF8B5A2B), width: 1),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text('Shield Kazanma', style: TextStyle(color: Colors.amber[100], fontSize: 16)),
                              ),
                              Switch(
                                value: shieldKazana,
                                onChanged: (bool yeniDeger) {
                                  setState(() {
                                    shieldKazana = yeniDeger;
                                  });
                                  _odaRef.child('ayarlar').update({'shield_kazana': yeniDeger});
                                },
                                activeColor: Colors.cyan[400],
                                inactiveThumbColor: Colors.grey,
                              ),
                            ],
                          ),
                          if (shieldKazana) ...[
                            SizedBox(height: 12),
                            Divider(color: Colors.brown[700]),
                            SizedBox(height: 12),
                            Text(
                              '📌 Not: Shield kazanma aktifken oynanacak oyunu (Kalkülasyon, Gizemli Kazı vb.) oda kurucusu seçer.',
                              style: TextStyle(color: Colors.grey[400], fontSize: 12, fontStyle: FontStyle.italic),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          SizedBox(height: 12),
                          Divider(color: Colors.brown[700]),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Masum Kanı Takibi',
                                  style: TextStyle(color: Colors.amber[100], fontSize: 16),
                                ),
                              ),
                              Switch(
                                value: masumKaniTutut,
                                onChanged: (bool yeniDeger) {
                                  setState(() {
                                    masumKaniTutut = yeniDeger;
                                    mevcutAyarlar['masum_kani_tutut'] = yeniDeger;
                                  });
                                  _odaRef.child('ayarlar').update({'masum_kani_tutut': yeniDeger});
                                },
                                activeColor: Colors.red[500],
                                inactiveThumbColor: Colors.grey,
                              ),
                            ],
                          ),
                          if (shieldKazana) ...[
                            SizedBox(height: 12),
                            Divider(color: Colors.brown[700]),
                            SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Shield Alacak Kişi Sayısı:',
                                    style: TextStyle(color: Colors.amber[100], fontSize: 14),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.remove_circle_outline, color: Colors.amber[700]),
                                  onPressed: () {
                                    int mevcut = (mevcutAyarlar['shield_alinacak_kisi_sayisi'] ?? 1).toInt();
                                    if (mevcut > 1) {
                                      mevcut--;
                                      setState(() {
                                        mevcutAyarlar['shield_alinacak_kisi_sayisi'] = mevcut;
                                      });
                                      _odaRef.child('ayarlar').update({'shield_alinacak_kisi_sayisi': mevcut});
                                    }
                                  },
                                ),
                                Text(
                                  (mevcutAyarlar['shield_alinacak_kisi_sayisi'] ?? 1).toString(),
                                  style: TextStyle(color: Colors.cyan[400], fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: Icon(Icons.add_circle_outline, color: Colors.amber[700]),
                                  onPressed: () {
                                    int mevcut = (mevcutAyarlar['shield_alinacak_kisi_sayisi'] ?? 1).toInt();
                                    if (mevcut < 4) {
                                      mevcut++;
                                      setState(() {
                                        mevcutAyarlar['shield_alinacak_kisi_sayisi'] = mevcut;
                                      });
                                      _odaRef.child('ayarlar').update({'shield_alinacak_kisi_sayisi': mevcut});
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      masumKaniTutut
                          ? '✓ Yanlış oylarda oyuncuların masum kanı sayacı artar ve profilde görünür'
                          : '✗ Masum kanı sistemi tamamen kapalı',
                      style: TextStyle(
                        color: masumKaniTutut ? Colors.redAccent : Colors.orange[300],
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      shieldKazana
                          ? '✓ Her oylamadan sonra minigame oynanacak\n✓ Oynanıp kazanılan shield ile kurtarılabilecek'
                          : '✗ Shield kazanma sistemi kapalı',
                      style: TextStyle(
                        color: shieldKazana ? Colors.cyanAccent : Colors.orange[300],
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Kapat',
                    style: TextStyle(color: Colors.amber[700], fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _oyunuBaslat(Map oyuncular, Map ayarlar) async {
    Map hazirKisiler = {};
    oyuncular.forEach((k, v) {
      if (v['hazir'] == true) {
        hazirKisiler[k] = v;
      }
    });

    if (hazirKisiler.length < oyuncular.length) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Herkes hazır olmalı! Oynamayacakları odadan çıkarın.")));
      return;
    }

    if (hazirKisiler.length < 3) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("En az 3 kişi hazır olmalı!")));
      return;
    }

    Map<String, dynamic> guncellemeler = {};
    for (String id in oyuncular.keys) {
      // FIX: Oyun her başladığında tüm oyuncuların sayacını sıfırla
      guncellemeler['oyuncular/$id/masum_oldurme_sayaci'] = 0;
      if (hazirKisiler.containsKey(id)) {
        guncellemeler['oyuncular/$id/oyunda_mi'] = true;
      } else {
        guncellemeler['oyuncular/$id/oyunda_mi'] = false;
        guncellemeler['oyuncular/$id/yasiyor_mu'] = false;
      }
    }

    List<String> idListesi = hazirKisiler.keys.cast<String>().toList();
    idListesi.shuffle();

    int vampirSayisi = ayarlar['vampir_sayisi'] ?? 1;
    int sifaciSayisi = ayarlar['sifaci_sayisi'] ?? 1;
    int soytariSayisi = ayarlar['soytari_sayisi'] ?? 0;
    int avciSayisi = ayarlar['avci_sayisi'] ?? 0;
    int gozcuSayisi = ayarlar['gozcu_sayisi'] ?? 0;

    for (int i = 0; i < idListesi.length; i++) {
      guncellemeler['oyuncular/${idListesi[i]}/yasiyor_mu'] = true;
      guncellemeler['oyuncular/${idListesi[i]}/gozcu_kullandi'] = null;
      guncellemeler['oyuncular/${idListesi[i]}/shield_var'] = false;

      String rol = 'Köylü';
      if (i < vampirSayisi) {
        rol = 'Vampir';
      } else if (i < vampirSayisi + sifaciSayisi) {
        rol = 'Şifacı';
      } else if (i < vampirSayisi + sifaciSayisi + soytariSayisi) {
        rol = 'Soytarı';
      } else if (i < vampirSayisi + sifaciSayisi + soytariSayisi + avciSayisi) {
        rol = 'Avcı';
      } else if (i < vampirSayisi + sifaciSayisi + soytariSayisi + avciSayisi + gozcuSayisi) {
        rol = 'Gözcü';
      }

      guncellemeler['oyuncular/${idListesi[i]}/rol'] = rol;
    }
    guncellemeler['durum'] = 'rol_gosterimi';
    guncellemeler['sonuc_mesaji'] = '';

    await _odaRef.child('son_korunan_id').remove();
    await _odaRef.child('gece_secimleri').remove();
    await _odaRef.child('gece_onaylari').remove();
    await _odaRef.child('avci_hedefi').remove();
    await _odaRef.update(guncellemeler);
  }

  Future<void> _geceyeGecVeyaShieldOyna(Map ayarlar, Map oyuncular) async {
    if (ayarlar['shield_kazana'] == true) {
      await _shield_kazanma_oyunu_baslat(oyuncular, ayarlar);
    } else {
      await _asamayaGec('gece');
    }
  }

  Future<void> _asamayaGec(String yeniDurum) async {
    await _odaRef.child('oylar').remove();
    await _odaRef.child('gece_secimleri').remove();
    await _odaRef.child('gece_onaylari').remove();

    Map<String, dynamic> up = {'durum': yeniDurum, 'sonuc_mesaji': ''};
    if (yeniDurum == 'gunduz') {
      up['gunduz_baslangic'] = ServerValue.timestamp;
      Map oyuncular = (await _odaRef.child('oyuncular').get()).value as Map? ?? {};
      Map<String, dynamic> shieldKaldir = {};
      oyuncular.forEach((uid, data) {
        shieldKaldir['oyuncular/$uid/shield_var'] = false;
        shieldKaldir['oyuncular/$uid/shield_kazandi'] = false;
      });
      await _odaRef.update(shieldKaldir);
    }
    if (yeniDurum == 'oylama') up['oylama_baslangic'] = ServerValue.timestamp;
    if (yeniDurum == 'gece') up['gece_baslangic'] = ServerValue.timestamp;
    await _odaRef.update(up);
  }

  Future<bool> _sonucKontrolVeUygula(
    String asama,
    String mesaj,
    String? olenId,
    Map oyuncular, {
    String? sonOlenId_db,
  }) async {
    int vCount = 0;
    int kCount = 0;
    List<String> vampirListesi = [];

    oyuncular.forEach((uid, data) {
      if (data['rol'] == 'Vampir') vampirListesi.add(data['isim']);
      if (uid == olenId) return;
      if (data['yasiyor_mu'] == true) {
        if (data['rol'] == 'Vampir')
          vCount++;
        else
          kCount++;
      }
    });

    String vampirIsimleri = vampirListesi.join(', ');

    if (vCount == 0) {
      await _odaRef.update({'durum': 'oyun_bitti', 'sonuc_mesaji': '🎉 KÖYLÜLER KAZANDI\nVampirler: $vampirIsimleri'});
      return true;
    } else if (vCount >= kCount) {
      await _odaRef.update({'durum': 'oyun_bitti', 'sonuc_mesaji': '🦇 VAMPİRLER KAZANDI\nVampirler: $vampirIsimleri'});
      return true;
    } else {
      Map<String, dynamic> up = {'durum': asama, 'sonuc_mesaji': mesaj};
      if (sonOlenId_db != null) up['son_olen_id'] = sonOlenId_db;
      if (asama == 'gunduz') up['gunduz_baslangic'] = ServerValue.timestamp;
      if (asama == 'oylama') up['oylama_baslangic'] = ServerValue.timestamp;
      if (asama == 'gece') up['gece_baslangic'] = ServerValue.timestamp;
      await _odaRef.update(up);
      return false;
    }
  }

  Future<void> _geceyiBitir(
    Map geceSecimleri,
    Map oyuncular,
    List<String> canliVampirler,
    List<String> canliSifacilar,
  ) async {
    String? vampirHedefi = canliVampirler.isNotEmpty ? geceSecimleri[canliVampirler.first] : null;
    String? sifaciHedefi = canliSifacilar.isNotEmpty ? geceSecimleri[canliSifacilar.first] : null;

    String sonucMesaji = "Gece olaysız geçti.";
    String? olenKisiId;

    if (sifaciHedefi != null) {
      await _odaRef.update({'son_korunan_id': sifaciHedefi});
    }

    if (vampirHedefi != null) {
      if (vampirHedefi == sifaciHedefi) {
        sonucMesaji = "Şifacı gece birini ölümden kurtardı!";
      } else {
        bool hedefShieldVarMi = oyuncular[vampirHedefi]?['shield_var'] ?? false;

        if (hedefShieldVarMi) {
          String korunanIsim = oyuncular[vampirHedefi]?['isim'] ?? 'Biri';
          sonucMesaji = "$korunanIsim 🛡️ shield ile korundu!";
          await _odaRef.child('oyuncular/$vampirHedefi').update({'shield_var': false, 'shield_kazandi': false});
        } else {
          String olenIsmi = oyuncular[vampirHedefi]?['isim'] ?? 'Biri';
          await _odaRef.child('oyuncular/$vampirHedefi').update({'yasiyor_mu': false});
          sonucMesaji = "$olenIsmi gece vampirler tarafından parçalandı!";
          olenKisiId = vampirHedefi;
        }
      }
    }

    if (olenKisiId != null) {
      await _sonucKontrolVeUygula('sabah_olum_raporu', sonucMesaji, olenKisiId, oyuncular, sonOlenId_db: olenKisiId);
    } else {
      await _sonucKontrolVeUygula('sabah_olum_raporu', sonucMesaji, olenKisiId, oyuncular);
    }

    await _odaRef.child('gece_secimleri').remove();
    await _odaRef.child('gece_onaylari').remove();
  }

  // FIX: Masum Kanı — Firebase'den fresh okuyarak stale data sorununu çözüyoruz
  // FIX 2: _oylamaBitiriliyor flag ile race condition önleniyor
  Future<void> _oylamayiBitir(Map oylar, Map oyuncular, Map ayarlar) async {
    if (_oylamaBitiriliyor) return; // Zaten çalışıyorsa çık
    _oylamaBitiriliyor = true;
    Map<String, int> oySayilari = {};
    oylar.forEach((kim, kime) => oySayilari[kime] = (oySayilari[kime] ?? 0) + 1);

    String sonucMesaji = "Kimse asılmadı.";
    String? olenKisiId;

    if (oySayilari.isNotEmpty) {
      int maxOy = oySayilari.values.reduce((a, b) => a > b ? a : b);
      List<String> enCokOyAlanlar = [];
      oySayilari.forEach((k, v) {
        if (v == maxOy) enCokOyAlanlar.add(k);
      });

      if (enCokOyAlanlar.length == 1) {
        String hedefId = enCokOyAlanlar.first;
        Map hedefOyunu = oyuncular[hedefId] ?? {};
        String olenIsmi = hedefOyunu['isim'] ?? 'Biri';
        String olenRol = hedefOyunu['rol'] ?? 'Köylü';

        if (olenRol == 'Soytarı') {
          await _odaRef.child('oyuncular/$hedefId').update({'yasiyor_mu': false});
          await _odaRef.update({'durum': 'oyun_bitti', 'sonuc_mesaji': "🤡 SOYTARI KAZANDI\n$olenIsmi"});
          return;
        }

        if (olenRol == 'Avcı') {
          await _odaRef.child('oyuncular/$hedefId').update({'yasiyor_mu': false});
          await _odaRef.update({
            'durum': 'avci_vurusu',
            'sonuc_mesaji': "Avcı ${olenIsmi} asıldı! Ancak tüfeği hala dolu...",
            'son_olen_id': hedefId,
          });
          return;
        }

        await _odaRef.child('oyuncular/$hedefId').update({'yasiyor_mu': false});
        sonucMesaji = "Halk $olenIsmi'ni asarak idam etti!";
        olenKisiId = hedefId;

        // FIX: Masum Kanı hesabı
        // Kural: Sadece en çok oy alan kişiye oy veren VE o kişi Köylü ise +1
        // Başka birine oy verip o ölmediyse sayaç artmaz
        if (olenRol == 'Köylü' && oylar.isNotEmpty) {
          // Firebase'den FRESH veri çek — StreamBuilder'dan gelen stale olabilir
          // ve çift artış hatasına yol açabilir
          DataSnapshot freshSnapshot = await _odaRef.child('oyuncular').get();
          Map freshOyuncular = freshSnapshot.value as Map? ?? {};

          // Masum Kanı ayarını kontrol et
          bool masumKaniTutut = ayarlar['masum_kani_tutut'] ?? false;

          Map<String, dynamic> guncellemeler = {};
          oylar.forEach((overen_id, hedef_id) {
            // Sadece ölen köylüye oy veren kişiler etkilenir
            if (hedef_id == hedefId) {
              // Masum Kanı tutma açıksa sayaç artır
              if (masumKaniTutut) {
                int mevcutSayac = 0;
                if (freshOyuncular[overen_id] != null) {
                  mevcutSayac = (freshOyuncular[overen_id]['masum_oldurme_sayaci'] as int?) ?? 0;
                }
                guncellemeler['oyuncular/$overen_id/masum_oldurme_sayaci'] = mevcutSayac + 1;
              }
            }
            // Başka birine oy verdi → hiçbir şey yapma
          });

          if (guncellemeler.isNotEmpty) {
            await _odaRef.update(guncellemeler);
          }
        }
      } else {
        sonucMesaji = "Oylar eşit çıktı ($maxOy oy), kimse asılmadı.";
      }
    } else {
      sonucMesaji = "Hiç oy kullanılmadı, kimse asılmadı.";
    }

    if (olenKisiId != null) {
      await _sonucKontrolVeUygula('aksam_olum_raporu', sonucMesaji, olenKisiId, oyuncular, sonOlenId_db: olenKisiId);
    } else {
      await _odaRef.child('son_olen_id').remove();
      await _sonucKontrolVeUygula('aksam_olum_raporu', sonucMesaji, null, oyuncular);
    }

    // Firebase'e yazma tamamlandı, flag'i sıfırla
    _oylamaBitiriliyor = false;
  }

  void _oyVer(String kime, String durum) {
    if (durum == 'oylama') {
      _odaRef.child('oylar').update({widget.benimUid: kime});
    } else if (durum == 'gece') {
      _odaRef.child('gece_secimleri').update({widget.benimUid: kime});
      _odaRef.child('gece_onaylari/${widget.benimUid}').remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _odaRef.onValue,
      builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        Map odaVerisi = snapshot.data!.snapshot.value as Map;
        String durum = odaVerisi['durum'] ?? 'bekleme';

        if (durum != _sonDurum) {
          _sonDurum = durum;
          _muzikYonetimi(durum);
          // Durum değişince oylama flag'ini sıfırla (yeni tur için)
          if (durum != 'oylama') {
            _oylamaBitiriliyor = false;
          }
        }

        String sonucMesaji = odaVerisi['sonuc_mesaji'] ?? '';
        Map oyuncular = odaVerisi['oyuncular'] ?? {};

        if (!oyuncular.containsKey(widget.benimUid)) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 80, color: Colors.red[800]),
                  SizedBox(height: 20),
                  Text("Odadan çıkarıldınız.", style: TextStyle(color: Colors.red[300], fontSize: 24)),
                  SizedBox(height: 30),
                  ElevatedButton.icon(
                    icon: Icon(Icons.arrow_back),
                    label: Text("Giriş Ekranına Dön", style: TextStyle(fontSize: 18, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[900],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => GirisEkrani()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }

        Map oylar = odaVerisi['oylar'] ?? {};
        Map geceSecimleri = odaVerisi['gece_secimleri'] ?? {};
        Map geceOnaylari = odaVerisi['gece_onaylari'] ?? {};
        Map ayarlar =
            odaVerisi['ayarlar'] ??
            {'vampir_sayisi': 1, 'sifaci_sayisi': 1, 'oylar_gizli': false, 'shield_kazana': false};
        String sonKorunanId = odaVerisi['son_korunan_id'] ?? '';

        Map benimBilgim = oyuncular[widget.benimUid] ?? {};
        bool yasiyorMuyum = benimBilgim['yasiyor_mu'] ?? false;
        String rolum = benimBilgim['rol'] ?? '';
        String benimCinsiyetim = benimBilgim['cinsiyet'] ?? 'erkek';

        List<String> canliVampirler = [];
        List<String> canliSifacilar = [];
        int canliOyuncuSayisi = 0;

        oyuncular.forEach((uid, o) {
          if (o['yasiyor_mu'] == true) {
            canliOyuncuSayisi++;
            if (o['rol'] == 'Vampir') canliVampirler.add(uid);
            if (o['rol'] == 'Şifacı') canliSifacilar.add(uid);
          }
        });

        Map shieldOyunuSecim =
            odaVerisi['shield_oyun_secim'] != null && odaVerisi['shield_oyun_secim'] is Map
                ? odaVerisi['shield_oyun_secim']
                : {};
        bool shieldSecimAktif = shieldOyunuSecim.isNotEmpty && (shieldOyunuSecim['basladi'] == true);

        dynamic benimSecimVerisi =
            shieldOyunuSecim['secimler'] != null && shieldOyunuSecim['secimler'] is Map
                ? shieldOyunuSecim['secimler'][widget.benimUid]
                : null;
        bool benSecimYaptimMi = benimSecimVerisi != null && (benimSecimVerisi is int || benimSecimVerisi is num);

        Map shieldOyunu = odaVerisi['shield_oyunu'] ?? {};
        bool shieldOyunuAktif = shieldOyunu.isNotEmpty && (shieldOyunu['basladi'] ?? false);
        Map benimCevap =
            shieldOyunu['cevaplar'] != null && shieldOyunu['cevaplar'] is Map
                ? shieldOyunu['cevaplar'][widget.benimUid] ?? {}
                : {};
        bool benCevapVerdimMi = benimCevap.isNotEmpty;

        Widget anaIcerik = Container();

        // Shield oyun seçim ekranı
        if (shieldSecimAktif && yasiyorMuyum && !benSecimYaptimMi) {
          anaIcerik = _buildShieldOyunSecimEkrani(shieldOyunuSecim, widget.benimUid, ayarlar);
        } else if (shieldSecimAktif && yasiyorMuyum && benSecimYaptimMi) {
          anaIcerik = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.how_to_vote, size: 80, color: Colors.purple[300]),
                SizedBox(height: 20),
                Text(
                  'OYUN SEÇİMİ YAPILDI',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.purple[300]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Text(
                  'Diğer kişilerin oylamasının bitmesi bekleniyor...',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
                SizedBox(height: 24),
                CircularProgressIndicator(color: Colors.purple[400]),
              ],
            ),
          );
        } else if (shieldOyunuAktif && yasiyorMuyum && !benCevapVerdimMi) {
          String oyunTipi = shieldOyunu['tip'] ?? 'matematik';

          if (oyunTipi == 'iksir') {
            anaIcerik = IksirKaynatmaOyunu(
              onFinished: (bool kazandi) async {
                int baslangic = shieldOyunu['basladi_zaman'] as int? ?? DateTime.now().millisecondsSinceEpoch;
                await _odaRef.child('shield_oyunu/cevaplar/${widget.benimUid}').set({
                  'dogru': kazandi,
                  'cevap': kazandi ? 1 : 0,
                  'zaman': DateTime.now().millisecondsSinceEpoch - baslangic,
                });
              },
            );
          } else if (oyunTipi == 'kazima') {
            // Kazıma oyunu UI
            anaIcerik = _buildShieldKazimaOyunuEkrani(shieldOyunu, widget.benimUid);
          } else if (oyunTipi == 'balon') {
            // Balon Patlatma oyunu UI
            anaIcerik = BalonPatlatmaOyunu(odaRef: _odaRef, benimUid: widget.benimUid);
          } else if (oyunTipi == 'zaman_algisi') {
            // Zaman Algısı oyunu UI
            anaIcerik = ZamanAlgisiOyunu(odaRef: _odaRef, benimUid: widget.benimUid);
          } else if (oyunTipi == 'algi_yanilmasi') {
            // Algı Yanılması oyunu UI
            anaIcerik = AlgiYanilmasiOyunu(odaRef: _odaRef, benimUid: widget.benimUid);
          } else {
            // Hesaplama oyunu UI
            anaIcerik = ValueListenableBuilder<String>(
              valueListenable: _shieldUserInputNotifier,
              builder: (context, userInput, _) {
                int kalanSaniye = 7;
                if (shieldOyunu['basladi_zaman'] != null) {
                  int baslangic = shieldOyunu['basladi_zaman'] as int;
                  int gecen = ((DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000).clamp(0, 7);
                  kalanSaniye = 7 - gecen;
                }

                Widget buildNumBtn(String text) {
                  bool disabled = userInput.length >= 2;
                  return Material(
                    color: disabled ? Colors.grey[900] : Color(0xFF2C2C2E),
                    shape: CircleBorder(),
                    clipBehavior: Clip.hardEdge,
                    child: InkWell(
                      onTap:
                          disabled
                              ? null
                              : () {
                                _shieldUserInputNotifier.value = userInput + text;
                              },
                      child: Container(
                        width: 65,
                        height: 65,
                        alignment: Alignment.center,
                        child: Text(
                          text,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w400,
                            color: disabled ? Colors.grey[700] : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                Widget buildActionBtn(IconData icon, Color bgColor, VoidCallback? onTap) {
                  return Material(
                    color: onTap == null ? Colors.grey[900] : bgColor,
                    shape: CircleBorder(),
                    clipBehavior: Clip.hardEdge,
                    child: InkWell(
                      onTap: onTap,
                      child: Container(
                        width: 65,
                        height: 65,
                        alignment: Alignment.center,
                        child: Icon(icon, size: 26, color: onTap == null ? Colors.grey[700] : Colors.white),
                      ),
                    ),
                  );
                }

                return Center(
                  child: SingleChildScrollView(
                    physics: NeverScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '⚡ SHIELD KAZANMA ⚡',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyan[400]),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 12),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Color(0xFF1A0F08),
                              border: Border.all(color: Colors.cyan[400]!, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  shieldOyunu['soru'] ?? '',
                                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.amber[300]),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Kalan: $kalanSaniye sn',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: kalanSaniye > 2 ? Colors.green[300] : Colors.red[300],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16),
                          Container(
                            width: 240,
                            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              border: Border.all(color: Colors.cyan[600]!, width: 1.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              userInput.isEmpty ? '?' : userInput,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w500,
                                color: userInput.isEmpty ? Colors.grey[600] : Colors.white,
                                letterSpacing: 2.0,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: 20),
                          Container(
                            width: 240,
                            child: Column(
                              children: [
                                for (var row in [
                                  ['1', '2', '3'],
                                  ['4', '5', '6'],
                                  ['7', '8', '9'],
                                  ['sil', '0', 'onayla'],
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children:
                                          row.map((keyAction) {
                                            if (keyAction == 'sil') {
                                              return buildActionBtn(
                                                Icons.backspace_outlined,
                                                Colors.orange[800]!,
                                                userInput.isNotEmpty
                                                    ? () {
                                                      _shieldUserInputNotifier.value = userInput.substring(
                                                        0,
                                                        userInput.length - 1,
                                                      );
                                                    }
                                                    : null,
                                              );
                                            } else if (keyAction == 'onayla') {
                                              return buildActionBtn(
                                                Icons.check,
                                                Colors.green[700]!,
                                                userInput.isNotEmpty
                                                    ? () async {
                                                      int userAnswer = int.tryParse(userInput) ?? 0;
                                                      int dogru_cevap = shieldOyunu['dogru_cevap'] ?? 0;
                                                      bool dogru_mu = userAnswer == dogru_cevap;
                                                      await _odaRef
                                                          .child('shield_oyunu/cevaplar/${widget.benimUid}')
                                                          .set({
                                                            'oyuncu_adi': benimBilgim['isim'] ?? 'Oyuncu',
                                                            'cevap': userAnswer,
                                                            'dogru': dogru_mu,
                                                            'zaman': ServerValue.timestamp,
                                                          });
                                                      _shieldUserInputNotifier.value = '';
                                                    }
                                                    : null,
                                              );
                                            } else {
                                              return buildNumBtn(keyAction);
                                            }
                                          }).toList(),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
        } else if (shieldOyunuAktif && benCevapVerdimMi) {
          bool sonuclarAciklandi = odaVerisi['shield_kazananlar'] != null;
          bool benShieldKazandimMi =
              sonuclarAciklandi &&
              (odaVerisi['shield_kazananlar'] is Map) &&
              (odaVerisi['shield_kazananlar'][widget.benimUid] ?? false);

          List<String> kazananIsimlerTumu = [];
          if (sonuclarAciklandi && (odaVerisi['shield_kazananlar'] is Map)) {
            (odaVerisi['shield_kazananlar'] as Map).keys.forEach((kid) {
              var o = oyuncular[kid];
              if (o != null) {
                kazananIsimlerTumu.add(o['isim'].toString());
              }
            });
          }

          bool dogruCevapVerdimMi = false;
          if (shieldOyunu['tip'] == 'kazima') {
            dogruCevapVerdimMi = benimCevap['secilen_index'] == shieldOyunu['dogru_index'];
          } else {
            dogruCevapVerdimMi = benimCevap['dogru'] == true;
          }

          anaIcerik = Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!sonuclarAciklandi) ...[
                      Icon(
                        dogruCevapVerdimMi ? Icons.check_circle_outline : Icons.cancel_outlined,
                        size: 80,
                        color: dogruCevapVerdimMi ? Colors.green[400] : Colors.red[400],
                      ),
                      SizedBox(height: 20),
                      Text(
                        (shieldOyunu['tip'] == 'balon' ||
                                shieldOyunu['tip'] == 'zaman_algisi' ||
                                shieldOyunu['tip'] == 'algi_yanilmasi')
                            ? 'SONUÇ BEKLENİYOR'
                            : (dogruCevapVerdimMi ? 'DOĞRU CEVAP!' : 'YANLIŞ CEVAP'),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color:
                              (shieldOyunu['tip'] == 'balon' ||
                                      shieldOyunu['tip'] == 'zaman_algisi' ||
                                      shieldOyunu['tip'] == 'algi_yanilmasi')
                                  ? Colors.cyan[400]
                                  : (dogruCevapVerdimMi ? Colors.green[400] : Colors.red[400]),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:
                              dogruCevapVerdimMi
                                  ? Colors.green[900]?.withValues(alpha: 0.5)
                                  : Colors.red[900]?.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: dogruCevapVerdimMi ? Colors.green[400]! : Colors.red[400]!,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          (shieldOyunu['tip'] == 'balon' ||
                                  shieldOyunu['tip'] == 'zaman_algisi' ||
                                  shieldOyunu['tip'] == 'algi_yanilmasi')
                              ? 'Performansın kaydedildi. Diğer oyuncuların sonuçları bekleniyor...'
                              : (dogruCevapVerdimMi
                                  ? 'Cevabı doğru bildin!\n\nDiğer oyunculara göre shield kazanıp kazanmadığın birazdan belli olacak...'
                                  : 'Oyundaki soruya maalesef yanlış cevap verdin.'),
                          style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: 30),
                      CircularProgressIndicator(color: Colors.cyan[400]),
                      SizedBox(height: 16),
                      Text(
                        'Diğer oyuncular bekleniyor...',
                        style: TextStyle(fontSize: 14, color: Colors.cyan[300], fontStyle: FontStyle.italic),
                      ),
                    ] else ...[
                      if (benShieldKazandimMi) ...[
                        Icon(Icons.shield, size: 80, color: Colors.green[300]),
                        SizedBox(height: 20),
                        Text(
                          '🎉 SHIELD KAZANDIN! 🎉',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green[300]),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green[900],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.green[300]!, width: 2),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '✅ En hızlılardan biri oldun!',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber[200]),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Vampir seni bu gece öldüremez!',
                                style: TextStyle(fontSize: 16, color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Icon(Icons.close_rounded, size: 80, color: Colors.red[400]),
                        SizedBox(height: 20),
                        Text(
                          '😔 KAZANAMADIN',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.red[400]),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red[900],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.red[400]!, width: 2),
                          ),
                          child: Column(
                            children: [
                              Text(
                                (shieldOyunu['tip'] == 'balon' ||
                                        shieldOyunu['tip'] == 'zaman_algisi' ||
                                        shieldOyunu['tip'] == 'algi_yanilmasi')
                                    ? 'Performansın diğer oyunculardan az kaldı'
                                    : (dogruCevapVerdimMi
                                        ? 'Cevabın doğruydu ama kazanmak için yeterince hızlı değildin!'
                                        : 'Yanlış cevap verdin ya da süren bitti!'),
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.amber[200]),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Vampir seni bu gece takip edebilir...',
                                style: TextStyle(fontSize: 14, color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 30),
                      Text(
                        'Sonuçlar hesaplandı... Hemen gece başlayacak',
                        style: TextStyle(fontSize: 13, color: Colors.amber[300], fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        } else if (shieldOyunuAktif && !yasiyorMuyum) {
          anaIcerik = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '⚡ Shield Oyunu Oynanıyor ⚡',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.cyan[400]),
                ),
                SizedBox(height: 20),
                Text('Ölüsün, sonuçları bekliyorsun...', style: TextStyle(fontSize: 16, color: Colors.orange[300])),
              ],
            ),
          );
        } else if (durum == 'bekleme') {
          anaIcerik = Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 20),
                      Icon(Icons.shield, size: 60, color: Colors.amber[700]),
                      Text(
                        "Davet Kodu: ${widget.odaKodu}",
                        style: TextStyle(fontSize: 30, color: Colors.amber, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "Kasaba Nüfusu: ${oyuncular.length}",
                        style: TextStyle(fontSize: 18, color: Colors.brown[300]),
                      ),
                      SizedBox(height: 20),
                      if (widget.benKurucuMuyum) ...[
                        Card(
                          color: Color(0xFF2C1E16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: Color(0xFF8B5A2B)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                Text(
                                  "Rol Dağılımı",
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber[200], fontSize: 18),
                                ),
                                Divider(color: Colors.brown[600]),
                                _rolSatiri(
                                  Icons.bloodtype,
                                  Colors.red[800]!,
                                  "Vampir",
                                  ayarlar['vampir_sayisi'],
                                  'vampir_sayisi',
                                  ayarlar,
                                  oyuncular.length,
                                ),
                                _rolSatiri(
                                  Icons.health_and_safety,
                                  Colors.blue[400]!,
                                  "Şifacı",
                                  ayarlar['sifaci_sayisi'],
                                  'sifaci_sayisi',
                                  ayarlar,
                                  oyuncular.length,
                                ),
                                _rolSatiri(
                                  Icons.theater_comedy,
                                  Colors.purple[300]!,
                                  "Soytarı",
                                  ayarlar['soytari_sayisi'] ?? 0,
                                  'soytari_sayisi',
                                  ayarlar,
                                  oyuncular.length,
                                ),
                                _rolSatiri(
                                  Icons.gps_fixed,
                                  Colors.orange[800]!,
                                  "Avcı",
                                  ayarlar['avci_sayisi'] ?? 0,
                                  'avci_sayisi',
                                  ayarlar,
                                  oyuncular.length,
                                ),
                                _rolSatiri(
                                  Icons.visibility,
                                  Colors.cyan[300]!,
                                  "Gözcü",
                                  ayarlar['gozcu_sayisi'] ?? 0,
                                  'gozcu_sayisi',
                                  ayarlar,
                                  oyuncular.length,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                      ],
                      ...oyuncular.entries.map((entry) {
                        String id = entry.key;
                        Map o = entry.value;
                        bool hazir = o['hazir'] == true;
                        bool kendimMi = id == widget.benimUid;

                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: Icon(Icons.person, color: Colors.brown[400]),
                            title: Text(o['isim'] ?? 'İsimsiz', style: TextStyle(fontSize: 18, color: Colors.white)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (kendimMi)
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: hazir ? Colors.green[800] : Colors.grey[700],
                                      padding: EdgeInsets.symmetric(horizontal: 12),
                                    ),
                                    onPressed: () {
                                      _odaRef.child('oyuncular/$id').update({'hazir': !hazir});
                                    },
                                    child: Text(hazir ? "Hazırım" : "Hazır", style: TextStyle(color: Colors.white)),
                                  )
                                else
                                  Icon(
                                    hazir ? Icons.check_circle : Icons.cancel,
                                    color: hazir ? Colors.green : Colors.grey,
                                  ),
                                if (widget.benKurucuMuyum && !kendimMi) ...[
                                  SizedBox(width: 8),
                                  IconButton(
                                    icon: Icon(Icons.person_remove, color: Colors.red[400]),
                                    tooltip: "Oyuncuyu Çıkar",
                                    onPressed: () async {
                                      bool? eminMi = await showDialog<bool>(
                                        context: context,
                                        builder:
                                            (ctx) => AlertDialog(
                                              backgroundColor: Colors.grey[900],
                                              title: Text("Oyuncuyu At", style: TextStyle(color: Colors.white)),
                                              content: Text(
                                                "${o['isim']} odadan çıkarılsın mı?",
                                                style: TextStyle(color: Colors.amber[100]),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(ctx, false),
                                                  child: Text("İptal", style: TextStyle(color: Colors.white)),
                                                ),
                                                TextButton(
                                                  onPressed: () => Navigator.pop(ctx, true),
                                                  child: Text("At", style: TextStyle(color: Colors.red)),
                                                ),
                                              ],
                                            ),
                                      );
                                      if (eminMi == true) {
                                        _odaRef.child('oyuncular/$id').remove();
                                      }
                                    },
                                  ),
                                ],
                              ],
                            ),
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.brown[800]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            tileColor: Color(0xFF1A0F08),
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              if (widget.benKurucuMuyum) ...[
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.settings, size: 24),
                    label: Text(
                      'AYARLAR',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF4A3728),
                      foregroundColor: Colors.amber[100],
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => _ayarlariGoster(ayarlar),
                  ),
                ),
                SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.play_arrow),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF800000),
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => _oyunuBaslat(oyuncular, ayarlar),
                    label: Text(
                      "KARTLARI DAĞIT (BAŞLAT)",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ],
          );
        } else if (durum == 'rol_gosterimi') {
          Color rolRengi = Colors.green;
          IconData rolIkon = Icons.agriculture;
          String resimYolu = 'assets/images/koylu_$benimCinsiyetim.png';

          if (rolum == 'Vampir') {
            rolRengi = Colors.red[700]!;
            rolIkon = Icons.bloodtype;
            resimYolu = 'assets/images/vampir_$benimCinsiyetim.png';
          }
          if (rolum == 'Şifacı') {
            rolRengi = Colors.blue[400]!;
            rolIkon = Icons.healing;
            resimYolu = 'assets/images/sifaci_$benimCinsiyetim.png';
          }
          if (rolum == 'Soytarı') {
            rolRengi = Colors.purple[400]!;
            rolIkon = Icons.theater_comedy;
            resimYolu = 'assets/images/soytari_$benimCinsiyetim.png';
          }
          if (rolum == 'Avcı') {
            rolRengi = Colors.orange[800]!;
            rolIkon = Icons.gps_fixed;
            resimYolu = 'assets/images/avci_$benimCinsiyetim.png';
          }
          if (rolum == 'Gözcü') {
            rolRengi = Colors.cyan[400]!;
            rolIkon = Icons.visibility;
            resimYolu = 'assets/images/gozcu_$benimCinsiyetim.png';
          }

          anaIcerik = Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Senin Kimliğin:", style: TextStyle(fontSize: 24, color: Colors.brown[300])),
                  SizedBox(height: 15),
                  Container(
                    width: 220,
                    height: 320,
                    decoration: BoxDecoration(
                      color: Color(0xFF1A0F08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: rolRengi, width: 3),
                      boxShadow: [BoxShadow(color: rolRengi.withOpacity(0.4), blurRadius: 20, spreadRadius: 2)],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset(
                        resimYolu,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (c, e, s) => Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [Icon(rolIkon, size: 90, color: rolRengi)],
                            ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    rolum.toUpperCase(),
                    style: TextStyle(
                      fontSize: 50,
                      fontWeight: FontWeight.bold,
                      color: rolRengi,
                      letterSpacing: 4,
                      shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                    ),
                  ),
                  SizedBox(height: 40),
                  if (widget.benKurucuMuyum)
                    ElevatedButton.icon(
                      onPressed: () => _geceyeGecVeyaShieldOyna(ayarlar, oyuncular),
                      icon: Icon(Icons.nights_stay, color: Colors.blueGrey[300]),
                      label: Text("GECEYE GEÇ (İLK AV)"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF1A0F08),
                        side: BorderSide(color: Colors.blueGrey, width: 1.5),
                        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                      ),
                    ),
                ],
              ),
            ),
          );
        } else if (durum == 'sabah_olum_raporu' || durum == 'aksam_olum_raporu') {
          bool isSabah = durum == 'sabah_olum_raporu';
          String olenId = odaVerisi['son_olen_id'] ?? '';
          Map olenKisi = oyuncular[olenId] ?? {};
          String oIsim = olenKisi['isim'] ?? 'Biri';
          String oRol = olenKisi['rol'] ?? 'Köylü';
          String oCins = olenKisi['cinsiyet'] ?? 'erkek';

          Color oRengi = Colors.green;
          String oResim = 'assets/images/koylu_$oCins.png';

          if (oRol == 'Vampir') {
            oRengi = Colors.red[700]!;
            oResim = 'assets/images/vampir_$oCins.png';
          }
          if (oRol == 'Şifacı') {
            oRengi = Colors.blue[400]!;
            oResim = 'assets/images/sifaci_$oCins.png';
          }
          if (oRol == 'Soytarı') {
            oRengi = Colors.purple[400]!;
            oResim = 'assets/images/soytari_$oCins.png';
          }
          if (oRol == 'Avcı') {
            oRengi = Colors.orange[800]!;
            oResim = 'assets/images/avci_$oCins.png';
          }
          if (oRol == 'Gözcü') {
            oRengi = Colors.cyan[400]!;
            oResim = 'assets/images/gozcu_$oCins.png';
          }

          if (isSabah && oRol == 'Köylü') {
            oResim = 'assets/images/diedatnight_koylu_$oCins.jpeg';
          }
          if (!isSabah && oRol == 'Köylü') {
            oResim = 'assets/images/died_koylu_$oCins.jpeg';
          }

          if (olenId.isEmpty) {
            String bosGeceResmi = 'assets/images/nodie.png';
            if (isSabah && (sonucMesaji.contains('shield') || sonucMesaji.contains('Şifacı'))) {
              bosGeceResmi = 'assets/images/shield.png';
            }

            anaIcerik = RevealedCard(
              imagePath: bosGeceResmi,
              title: isSabah ? "SESSİZ GECE" : "İDAM YOK",
              subtitle: sonucMesaji.isNotEmpty ? sonucMesaji : "Kimse ölmedi.",
              buttonLabel: widget.benKurucuMuyum ? "DEVAM ET" : "BEKLEYİN...",
              themeColor: Colors.grey,
              onContinue:
                  widget.benKurucuMuyum
                      ? () => isSabah ? _asamayaGec("gunduz") : _geceyeGecVeyaShieldOyna(ayarlar, oyuncular)
                      : () {},
            );
          } else {
            String subtitle = '';
            if (isSabah) {
              if (oRol == 'Köylü') {
                subtitle = "$oIsim, gece yarısı VAMPİR'ler tarafından katledildi!";
              } else {
                subtitle = "$oIsim ($oRol) öldü.\n$sonucMesaji";
              }
            } else {
              if (oRol == 'Köylü') {
                subtitle = "Halk oylaması ile $oIsim asıldı. Ve o masum bir KÖYLÜ'ydü.";
              } else {
                subtitle = "$oIsim ($oRol) öldü.\n$sonucMesaji";
              }
            }

            anaIcerik = RevealedCard(
              imagePath: oResim,
              title: isSabah ? "CİNAYET!" : "İDAM!",
              subtitle: subtitle,
              buttonLabel: widget.benKurucuMuyum ? "DEVAM ET" : "BEKLEYİN...",
              themeColor: oRengi,
              onContinue:
                  widget.benKurucuMuyum
                      ? () => isSabah ? _asamayaGec("gunduz") : _geceyeGecVeyaShieldOyna(ayarlar, oyuncular)
                      : () {},
            );
          }
        } else if (durum == 'gunduz' || durum == 'oylama' || durum == 'gece' || durum == 'avci_vurusu') {
          anaIcerik = Column(
            children: [
              if (sonucMesaji.isNotEmpty && (durum == 'gunduz' || durum == 'avci_vurusu'))
                Container(
                  padding: EdgeInsets.all(16),
                  margin: EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Color(0xFF330000),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[900]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.announcement, color: Colors.amber),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "KASABA SÖZCÜSÜ: $sonucMesaji",
                          style: TextStyle(color: Colors.amber[100], fontSize: 16, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ),
              if (durum == 'avci_vurusu')
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    "🔫 AVCI VURUŞU! Avcı son bir kişiyi yanına alacak.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: Colors.red[800], fontWeight: FontWeight.bold),
                  ),
                ),
              if (durum == 'gunduz')
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Column(
                    children: [
                      Text(
                        "☀️ Gündüz Vakti! Meydanda konuşun, tartışın.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, color: Colors.amber[400]),
                      ),
                      if (odaVerisi['gunduz_baslangic'] != null)
                        StreamBuilder(
                          stream: Stream.periodic(Duration(seconds: 1)),
                          builder: (context, snapshot) {
                            int baslangic =
                                int.tryParse(odaVerisi['gunduz_baslangic'].toString()) ??
                                DateTime.now().millisecondsSinceEpoch;
                            int kalanSaniye = 90 - ((DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000);
                            if (kalanSaniye < 0) kalanSaniye = 0;
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                "🕰️ Kalan Süre: $kalanSaniye sn",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: kalanSaniye > 15 ? Colors.white : Colors.red,
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              if (durum == 'oylama')
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Column(
                    children: [
                      Text(
                        "⚖️ HALK MAHKEMESİ\nKararınızı Verin!",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, color: Colors.amber[200], fontWeight: FontWeight.bold),
                      ),
                      if (odaVerisi['oylama_baslangic'] != null)
                        StreamBuilder(
                          stream: Stream.periodic(Duration(seconds: 1)),
                          builder: (context, snapshot) {
                            int baslangic =
                                int.tryParse(odaVerisi['oylama_baslangic'].toString()) ??
                                DateTime.now().millisecondsSinceEpoch;
                            int gecenSure = ((DateTime.now().millisecondsSinceEpoch - baslangic) / 1000).floor();
                            int kalanSaniye = 20 - gecenSure;

                            if (kalanSaniye <= 0) {
                              kalanSaniye = 0;
                              if (widget.benKurucuMuyum) {
                                Future.delayed(Duration.zero, () {
                                  if (odaVerisi['durum'] == 'oylama') {
                                    _oylamayiBitir(oylar, oyuncular, ayarlar);
                                  }
                                });
                              }
                            }

                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                "⏳ Süre: $kalanSaniye",
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: kalanSaniye > 5 ? Colors.white : Colors.red,
                                ),
                              ),
                            );
                          },
                        ),
                      SizedBox(height: 10),
                      Text(
                        "Oylama eşit çıkarsa kimse asılmayacak.",
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              if (durum == 'gece')
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Column(
                    children: [
                      Text(
                        rolum == 'Vampir'
                            ? "🦇 Hedefinizi seçin ve onaylayın."
                            : (rolum == 'Şifacı'
                                ? "🌿 İyileştireceğin kişiyi seç ve onayla."
                                : "🦇 Hedefinizi seçin ve onaylayın."),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          color:
                              rolum == 'Vampir'
                                  ? Colors.red[600]
                                  : (rolum == 'Şifacı' ? Colors.blue[300] : Colors.grey[500]),
                        ),
                      ),
                      if (benimBilgim['shield_var'] == true) ...[
                        SizedBox(height: 12),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.cyan[900],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.cyan[300]!, width: 2),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shield, color: Colors.cyan[300], size: 24),
                              SizedBox(width: 8),
                              Text(
                                '🛡️ Shield seni vampirlerden korur!',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.cyan[100]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              if (!yasiyorMuyum)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    "💀 ÖLÜSÜN. HER ŞEYİ GÖRÜYORSUN.",
                    style: TextStyle(fontSize: 20, color: Colors.red[800], fontWeight: FontWeight.bold),
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: oyuncular.length,
                  itemBuilder: (context, index) {
                    String id = oyuncular.keys.elementAt(index);
                    Map hedef = oyuncular[id];
                    if (hedef['oyunda_mi'] == false) return SizedBox.shrink();
                    bool karsiYasiyorMu = hedef['yasiyor_mu'] ?? false;

                    int aldigiOy = 0;
                    List<String> banaOyVerenler = [];

                    oylar.forEach((kim, kime) {
                      if (kime == id) {
                        aldigiOy++;
                        if (durum == 'oylama') banaOyVerenler.add(oyuncular[kim]?['isim'] ?? 'Biri');
                      }
                    });

                    bool oylamadaAdayimMi = oylar[widget.benimUid] == id;
                    bool benimGeceAdayim = geceSecimleri[widget.benimUid] == id;

                    String gRol = hedef['rol'] ?? '';
                    bool benimTakimArkasimMi = rolum == 'Vampir' && gRol == 'Vampir';
                    bool rolGizliMi =
                        (yasiyorMuyum || (durum == 'avci_vurusu' && rolum == 'Avcı')) &&
                        karsiYasiyorMu &&
                        id != widget.benimUid &&
                        durum != 'oyun_bitti' &&
                        !benimTakimArkasimMi;

                    Color? kartRengi = durum == 'gece' ? Color(0xFF1A0F08) : Color(0xFF2C1E16);
                    Color yaziRengi =
                        karsiYasiyorMu ? (durum == 'gece' ? Colors.grey[700]! : Colors.amber[100]!) : Colors.red[900]!;

                    if (durum == 'oylama' && oylamadaAdayimMi) kartRengi = Colors.brown[800];
                    if (durum == 'gece' && benimGeceAdayim) {
                      if (rolum == 'Vampir')
                        kartRengi = Color(0xFF500000);
                      else if (rolum == 'Şifacı')
                        kartRengi = Colors.blue[900];
                      else
                        kartRengi = Colors.brown[700];
                    }

                    if (!karsiYasiyorMu) kartRengi = Colors.black45;

                    String ekBilgi = karsiYasiyorMu ? "DİRİ" : "ÖLÜ";
                    if (!rolGizliMi && gRol.isNotEmpty) ekBilgi += " - $gRol";

                    bool oyKullandiMi = oylar.containsKey(id);
                    bool oylarGizli = ayarlar['oylar_gizli'] == true;

                    Color sinirRengi = Colors.brown[900]!;
                    if (oylamadaAdayimMi || benimGeceAdayim) {
                      sinirRengi = Colors.amber[700]!;
                    } else if (durum == 'oylama' && oylarGizli && oyKullandiMi) {
                      sinirRengi = Colors.green[600]!;
                    }

                    return Card(
                      color: kartRengi,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: sinirRengi, width: 1.5),
                      ),
                      child: ListTile(
                        leading: Icon(karsiYasiyorMu ? Icons.person : Icons.close, color: yaziRengi),
                        title: Text(
                          "${hedef['isim']} ($ekBilgi)",
                          style: TextStyle(
                            fontSize: 18,
                            color: yaziRengi,
                            decoration: karsiYasiyorMu ? TextDecoration.none : TextDecoration.lineThrough,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (durum == 'oylama' && banaOyVerenler.isNotEmpty && !(ayarlar['oylar_gizli'] ?? false))
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  "Oy verenler: ${banaOyVerenler.join(', ')}",
                                  style: TextStyle(color: Colors.amber[400], fontSize: 14, fontStyle: FontStyle.italic),
                                ),
                              )
                            else if (durum == 'gece' && karsiYasiyorMu && geceSecimleri[id] == null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  "(bekleniyor)",
                                  style: TextStyle(
                                    color: Colors.orange[300],
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            Builder(
                              builder: (context) {
                                // Masum Kanı gösterilsin mi kontrol et
                                bool masumKaniTutut = ayarlar['masum_kani_tutut'] ?? false;

                                int maasumKani = 0;
                                try {
                                  if (hedef['masum_oldurme_sayaci'] != null) {
                                    maasumKani = (hedef['masum_oldurme_sayaci'] as int?) ?? 0;
                                  }
                                } catch (e) {
                                  maasumKani = 0;
                                }

                                if (maasumKani > 0 && masumKaniTutut) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      "🔴 Masum Kanı: $maasumKani",
                                      style: TextStyle(
                                        color: Colors.red[300],
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                }
                                return SizedBox.shrink();
                              },
                            ),
                          ],
                        ),
                        onTap: () async {
                          if (durum == 'avci_vurusu' && rolum == 'Avcı' && karsiYasiyorMu) {
                            bool? eminMi = await showDialog<bool>(
                              context: context,
                              builder:
                                  (ctx) => AlertDialog(
                                    backgroundColor: Colors.grey[900],
                                    title: Text("Son Kurşun", style: TextStyle(color: Colors.red)),
                                    content: Text("${hedef['isim']} isimli kişiyi vurmak istiyor musun?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: Text("İptal", style: TextStyle(color: Colors.white)),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        child: Text(
                                          "VUR!",
                                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                            );

                            if (eminMi == true) {
                              await _odaRef.child('oyuncular/$id').update({'yasiyor_mu': false});
                              await _sonucKontrolVeUygula(
                                'aksam_olum_raporu',
                                "Avcı son nefesinde ${hedef['isim']}'i vurdu!",
                                id,
                                oyuncular,
                                sonOlenId_db: id,
                              );
                            }
                            return;
                          }

                          if (durum == 'gece' && rolum == 'Gözcü' && yasiyorMuyum && karsiYasiyorMu) {
                            bool kullanmisMi = oyuncular[widget.benimUid]['gozcu_kullandi'] == true;
                            if (!kullanmisMi) {
                              bool? ogren = await showDialog<bool>(
                                context: context,
                                builder:
                                    (ctx) => AlertDialog(
                                      backgroundColor: Colors.grey[900],
                                      title: Text("Gözcü Yeteneği", style: TextStyle(color: Colors.cyan)),
                                      content: Text(
                                        "${hedef['isim']} kişisinin rolünü öğrenmek istiyor musun? (Sadece 1 kez)",
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx, false),
                                          child: Text("Hayır", style: TextStyle(color: Colors.white)),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx, true),
                                          child: Text(
                                            "ÖĞREN",
                                            style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                              );

                              if (ogren == true) {
                                String oRol = hedef['rol'] ?? 'Köylü';
                                bool kopyaVampir = oRol == 'Vampir';
                                await showDialog(
                                  context: context,
                                  builder:
                                      (ctx) => AlertDialog(
                                        backgroundColor: Colors.black,
                                        title: Text("Rol İfşası", style: TextStyle(color: Colors.cyan)),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              kopyaVampir ? Icons.bloodtype : Icons.person,
                                              size: 60,
                                              color: kopyaVampir ? Colors.red : Colors.green,
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              "${hedef['isim']} bir ${kopyaVampir ? 'VAMPİR!' : 'MASUM.'}",
                                              style: TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                                color: kopyaVampir ? Colors.red : Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Tamam")),
                                        ],
                                      ),
                                );
                                await _odaRef.child('oyuncular/${widget.benimUid}').update({'gozcu_kullandi': true});
                              }
                            }
                          }

                          if (yasiyorMuyum && karsiYasiyorMu && (durum == 'oylama' || durum == 'gece')) {
                            if (durum == 'oylama' && odaVerisi['oylama_baslangic'] != null) {
                              int baslangic = int.tryParse(odaVerisi['oylama_baslangic'].toString()) ?? 0;
                              int gecenSaniye = (DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000;
                              if (gecenSaniye >= 30) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text("Oylama süresi doldu!")));
                                return;
                              }
                            }
                            if (durum == 'gece' && odaVerisi['gece_baslangic'] != null) {
                              int baslangic = int.tryParse(odaVerisi['gece_baslangic'].toString()) ?? 0;
                              int gecenSaniye = (DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000;
                              if (gecenSaniye >= 30) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text("Gece seçim süresi doldu!")));
                                return;
                              }
                            }

                            if (durum == 'gece' && rolum == 'Şifacı' && sonKorunanId == id) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Tıbbi kural: Aynı kişiye üst üste iki gece ilaç veremezsin!"),
                                  backgroundColor: Colors.red[900],
                                ),
                              );
                              return;
                            }
                            _oyVer(id, durum);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        } else if (durum == 'oyun_bitti') {
          bool vampirKazanmisMi = sonucMesaji.contains("VAMPİRLER KAZANDI");
          bool soytariKazanmisMi = sonucMesaji.contains("SOYTARI KAZANDI");

          String img = 'assets/images/koylu_erkek.png';
          if (vampirKazanmisMi) img = 'assets/images/vampir_erkek.png';
          if (soytariKazanmisMi) img = 'assets/images/soytari_erkek.png';

          Color theme = Colors.green[800]!;
          if (vampirKazanmisMi) theme = Colors.red[900]!;
          if (soytariKazanmisMi) theme = Colors.purple[800]!;

          String title = "KÖYLÜLER KAZANDI";
          if (vampirKazanmisMi) title = "VAMPİRLER KAZANDI";
          if (soytariKazanmisMi) title = "SOYTARI KAZANDI";

          anaIcerik = RevealedCard(
            imagePath: img,
            title: title,
            subtitle: sonucMesaji,
            buttonLabel: widget.benKurucuMuyum ? "YENİ OYUN (LOBİ)" : "KURUCU BEKLENİYOR...",
            themeColor: theme,
            onContinue:
                widget.benKurucuMuyum
                    ? () async {
                      await _odaRef.child('oylar').remove();
                      await _odaRef.child('gece_secimleri').remove();
                      await _odaRef.child('gece_onaylari').remove();
                      await _odaRef.child('avci_hedefi').remove();
                      Map<String, dynamic> up = {'durum': 'bekleme', 'sonuc_mesaji': ''};
                      oyuncular.forEach((k, v) => up['oyuncular/$k/hazir'] = false);
                      await _odaRef.update(up);
                    }
                    : () {},
          );
        }

        List<Widget> altButonlar = [];

        if (durum == 'gece' && yasiyorMuyum) {
          bool onayladimMi = geceOnaylari[widget.benimUid] == true;
          String? benimSecimim = geceSecimleri[widget.benimUid];

          if (benimSecimim != null) {
            altButonlar.add(
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: widget.benKurucuMuyum ? 10 : 0),
                child: ElevatedButton.icon(
                  icon: Icon(
                    onayladimMi ? Icons.check_circle : Icons.warning,
                    color: onayladimMi ? Colors.green : Colors.white,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        onayladimMi ? Colors.green[900] : (rolum == 'Köylü' ? Colors.brown[700] : Colors.red[800]),
                    padding: EdgeInsets.all(15),
                  ),
                  onPressed:
                      onayladimMi
                          ? null
                          : () {
                            if (rolum == 'Vampir') {
                              bool uzlasmaVar = true;
                              for (String vId in canliVampirler) {
                                if (geceSecimleri[vId] != benimSecimim) {
                                  uzlasmaVar = false;
                                  break;
                                }
                              }
                              if (!uzlasmaVar) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Tüm vampirler aynı kişiyi seçmeli! Kan damlalarını takip et."),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                            }
                            _odaRef.child('gece_onaylari').update({widget.benimUid: true});
                          },
                  label: Text(
                    onayladimMi ? "MÜHÜRLENDİ" : (rolum == 'Köylü' ? "RÜYAYI ONAYLA" : "HEDEFİ ONAYLA"),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            );
          }
        }

        if (widget.benKurucuMuyum &&
            durum != 'bekleme' &&
            durum != 'rol_gosterimi' &&
            durum != 'oyun_bitti' &&
            !durum.contains('rapor')) {
          bool geceIslemleriTamamlandiMi = true;
          for (String uid in oyuncular.keys) {
            if (oyuncular[uid]['yasiyor_mu'] == true) {
              if (geceSecimleri[uid] == null) {
                geceIslemleriTamamlandiMi = false;
                break;
              }
              if (geceOnaylari[uid] != true) {
                geceIslemleriTamamlandiMi = false;
                break;
              }
            }
          }

          altButonlar.add(
            StreamBuilder(
              stream: Stream.periodic(Duration(seconds: 1)),
              builder: (context, snapshot) {
                bool oylamaZamanDoldu = false;
                if (durum == 'oylama' && odaVerisi['oylama_baslangic'] != null) {
                  int baslangic =
                      int.tryParse(odaVerisi['oylama_baslangic'].toString()) ?? DateTime.now().millisecondsSinceEpoch;
                  if (((DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000) >= 20) oylamaZamanDoldu = true;
                }

                bool geceZamanDoldu = false;
                if (durum == 'gece' && odaVerisi['gece_baslangic'] != null) {
                  int baslangic =
                      int.tryParse(odaVerisi['gece_baslangic'].toString()) ?? DateTime.now().millisecondsSinceEpoch;
                  if (((DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000) >= 30) geceZamanDoldu = true;
                }

                bool geceBitebilir = geceIslemleriTamamlandiMi || geceZamanDoldu;

                Color? hButonRengi = Colors.grey[900];
                if (durum == 'gunduz') hButonRengi = Colors.brown[800];
                if (durum == 'oylama') hButonRengi = Colors.grey[600];
                if (durum == 'gece') hButonRengi = geceBitebilir ? Color(0xFF800000) : Colors.black;

                return SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hButonRengi,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed:
                        durum == 'oylama'
                            ? null
                            : () async {
                              if (durum == 'gunduz') {
                                _asamayaGec('oylama');
                              } else if (durum == 'gece') {
                                if (!geceBitebilir) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Karanlıkta birileri hala uykuya dalmadı... Herkesin mühürlemesini bekleyin.",
                                      ),
                                      backgroundColor: Colors.black,
                                    ),
                                  );
                                  return;
                                }
                                await _geceyiBitir(geceSecimleri, oyuncular, canliVampirler, canliSifacilar);
                              }
                            },
                    child: Text(
                      durum == 'gunduz'
                          ? "MEYDANI TOPLA (OYLAMA)"
                          : (durum == 'oylama'
                              ? "OYLAMA DEVAM EDİYOR... (OTOMATIK BİTECEK)"
                              : (geceBitebilir ? "GECEYİ BİTİR & SABAH YAP" : "HERKESİN UYUMASI BEKLENİYOR...")),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color:
                            (durum == 'oylama') || (durum == 'gece' && !geceBitebilir)
                                ? Colors.grey[600]
                                : Colors.amber[100],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }

        return Scaffold(
          backgroundColor: durum == 'gece' ? Colors.black : Color(0xFF1F1109),
          appBar:
              durum == 'gece'
                  ? null
                  : AppBar(
                    title: Text("Oda: ${widget.odaKodu}", style: TextStyle(color: Colors.amber[200])),
                    backgroundColor: Color(0xFF331A0F),
                    actions: [
                      IconButton(
                        icon: Icon(Icons.refresh, color: Colors.amber[200]),
                        tooltip: "Güncellemeleri Yükle",
                        onPressed: _guncelleVeYenile,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Center(
                          child: Text(
                            yasiyorMuyum ? "CANLI ($rolum)" : "ÖLÜ",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: yasiyorMuyum ? Colors.green[300] : Colors.red[800],
                            ),
                          ),
                        ),
                      ),
                      if (widget.benKurucuMuyum)
                        IconButton(
                          icon: Icon(_sesAcikMi ? Icons.volume_up : Icons.volume_off, color: Colors.amber[400]),
                          onPressed: _sesiAcKapat,
                        ),
                    ],
                  ),
          body: Padding(padding: const EdgeInsets.all(16.0), child: anaIcerik),
          bottomNavigationBar:
              altButonlar.isNotEmpty
                  ? Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: durum == 'gece' ? Colors.black : Color(0xFF1A0F08),
                      border: Border(top: BorderSide(color: Color(0xFF8B5A2B), width: 2)),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: altButonlar),
                  )
                  : null,
        );
      },
    );
  }

  // Yardımcı: Rol satırı widget'ı (bekleme ekranı için)
  Widget _rolSatiri(
    IconData ikon,
    Color ikonRengi,
    String rolAdi,
    dynamic sayi,
    String ayarAdi,
    Map ayarlar,
    int toplamOyuncu,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(ikon, color: ikonRengi),
        SizedBox(width: 8),
        Text("$rolAdi: $sayi", style: TextStyle(color: Colors.white, fontSize: 16)),
        Spacer(),
        IconButton(
          icon: Icon(Icons.remove_circle_outline, color: Colors.amber[700]),
          onPressed: () => _ayarlariGuncelle(ayarAdi, -1, ayarlar, toplamOyuncu),
        ),
        IconButton(
          icon: Icon(Icons.add_circle_outline, color: Colors.amber[700]),
          onPressed: () => _ayarlariGuncelle(ayarAdi, 1, ayarlar, toplamOyuncu),
        ),
      ],
    );
  }
}

// ==========================================
// REVEALED CARD WIDGET
// ==========================================
class RevealedCard extends StatefulWidget {
  final String imagePath;
  final String title;
  final String subtitle;
  final VoidCallback onContinue;
  final String buttonLabel;
  final Color themeColor;

  const RevealedCard({
    Key? key,
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.onContinue,
    required this.buttonLabel,
    this.themeColor = Colors.red,
  }) : super(key: key);

  @override
  _RevealedCardState createState() => _RevealedCardState();
}

class _RevealedCardState extends State<RevealedCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(seconds: 3), vsync: this);
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Interval(0.0, 0.5, curve: Curves.easeIn)));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: widget.themeColor,
                    shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                  ),
                ),
                SizedBox(height: 20),
                Container(
                  width: 240,
                  height: 340,
                  decoration: BoxDecoration(
                    color: Color(0xFF1A0F08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: widget.themeColor, width: 4),
                    boxShadow: [BoxShadow(color: widget.themeColor.withOpacity(0.5), blurRadius: 30, spreadRadius: 5)],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      widget.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (c, e, s) => Center(child: Icon(Icons.broken_image, size: 80, color: widget.themeColor)),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontStyle: FontStyle.italic, color: Colors.amber[100]),
                ),
                SizedBox(height: 40),
                FadeTransition(
                  opacity: _controller.drive(CurveTween(curve: Interval(0.7, 1.0, curve: Curves.easeIn))),
                  child: ElevatedButton.icon(
                    onPressed: widget.onContinue,
                    icon: Icon(Icons.arrow_forward, color: Colors.white),
                    label: Text(widget.buttonLabel),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.themeColor.withOpacity(0.8),
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Kazıma kartı şık widget'ı — silgi / tiner efekti
// ============================================================
class ScratchOptionCard extends StatefulWidget {
  final Key? key;
  final String text;
  final String label;
  final bool isSelected;
  final bool confirmed;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback? onSelected;

  const ScratchOptionCard({
    this.key,
    required this.text,
    required this.label,
    required this.isSelected,
    required this.confirmed,
    required this.isCorrect,
    required this.isWrong,
    this.onSelected,
  }) : super(key: key);

  @override
  State<ScratchOptionCard> createState() => _ScratchOptionCardState();
}

class _ScratchOptionCardState extends State<ScratchOptionCard> {
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];
  bool _revealed = false;
  Size _areaSize = Size.zero;

  final Set<int> _scratchedCells = {};
  static const int _gridCols = 20;
  static const int _gridRows = 6;

  void _onPanStart(DragStartDetails details) {
    if (_revealed) return;
    _currentStroke = [details.localPosition];
    _strokes.add(_currentStroke);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_revealed) return;
    setState(() {
      _currentStroke.add(details.localPosition);
      _trackProgress(details.localPosition);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_revealed) return;
    _currentStroke = [];
  }

  void _trackProgress(Offset point) {
    if (_areaSize == Size.zero) return;
    final cellW = _areaSize.width / _gridCols;
    final cellH = _areaSize.height / _gridRows;
    const radius = 20.0;

    for (double dx = -radius; dx <= radius; dx += cellW * 0.5) {
      for (double dy = -radius; dy <= radius; dy += cellH * 0.5) {
        final px = point.dx + dx;
        final py = point.dy + dy;
        if (px < 0 || py < 0 || px >= _areaSize.width || py >= _areaSize.height) {
          continue;
        }
        final col = (px / cellW).floor().clamp(0, _gridCols - 1);
        final row = (py / cellH).floor().clamp(0, _gridRows - 1);
        _scratchedCells.add(row * _gridCols + col);
      }
    }

    final progress = _scratchedCells.length / (_gridCols * _gridRows);
    if (progress >= 0.40 && !_revealed) {
      _revealed = true;
      if (widget.onSelected != null) {
        widget.onSelected!();
      }
    }
  }

  Color _getBorderColor() {
    if (widget.confirmed && widget.isCorrect) return Colors.green;
    if (widget.confirmed && widget.isWrong) return Colors.red;
    if (widget.isSelected) return Colors.amber;
    return Colors.deepPurple.withOpacity(0.3);
  }

  Color _getBackgroundColor() {
    if (widget.confirmed && widget.isCorrect) return Colors.green.withOpacity(0.15);
    if (widget.confirmed && widget.isWrong) return Colors.red.withOpacity(0.15);
    if (widget.isSelected) return Colors.amber.withOpacity(0.1);
    return const Color(0xFF16213e);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _revealed ? widget.onSelected : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 72,
        decoration: BoxDecoration(
          color: _getBackgroundColor(),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _getBorderColor(), width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 72,
              decoration: BoxDecoration(
                color: widget.isSelected ? Colors.amber.withOpacity(0.2) : Colors.deepPurple.withOpacity(0.15),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
              ),
              child: Center(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.isSelected ? Colors.amber : Colors.white54,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _areaSize = Size(constraints.maxWidth, 72);
                  return ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    child: GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      child: Stack(
                        children: [
                          Container(
                            width: constraints.maxWidth,
                            height: 72,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              widget.text,
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                            ),
                          ),
                          if (!_revealed)
                            Positioned.fill(
                              child: CustomPaint(
                                size: Size(constraints.maxWidth, 72),
                                painter: _ScratchPaintLayer(strokes: _strokes, eraserRadius: 20),
                                isComplex: true,
                                willChange: true,
                              ),
                            ),
                          if (!_revealed && _strokes.isEmpty)
                            Container(
                              width: constraints.maxWidth,
                              height: 72,
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Transform.rotate(
                                    angle: -0.3,
                                    child: const Icon(Icons.cleaning_services_rounded, color: Colors.white38, size: 18),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Kazı (Sürükle)',
                                    style: TextStyle(color: Colors.white38, fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          if (widget.confirmed && widget.isCorrect)
                            const Positioned(
                              right: 12,
                              top: 0,
                              bottom: 0,
                              child: Center(child: Icon(Icons.check_circle, color: Colors.green, size: 28)),
                            ),
                          if (widget.confirmed && widget.isWrong)
                            const Positioned(
                              right: 12,
                              top: 0,
                              bottom: 0,
                              child: Center(child: Icon(Icons.cancel, color: Colors.red, size: 28)),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScratchPaintLayer extends CustomPainter {
  final List<List<Offset>> strokes;
  final double eraserRadius;

  _ScratchPaintLayer({required this.strokes, required this.eraserRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.saveLayer(rect, Paint());

    final bgPaint =
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF6c5ce7), Color(0xFF8e7cf7), Color(0xFF6c5ce7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    final rand = Random(42);
    final dotPaint = Paint();
    for (int i = 0; i < 100; i++) {
      dotPaint.color = Colors.white.withOpacity(rand.nextDouble() * 0.1);
      canvas.drawCircle(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
        rand.nextDouble() * 3 + 0.5,
        dotPaint,
      );
    }

    final erasePaint =
        Paint()
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = eraserRadius * 2;

    final eraseCirclePaint =
        Paint()
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.fill;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;

      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, eraserRadius, eraseCirclePaint);
      } else {
        final path = Path();
        path.moveTo(stroke.first.dx, stroke.first.dy);

        for (int i = 1; i < stroke.length; i++) {
          final prev = stroke[i - 1];
          final curr = stroke[i];
          final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
          path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
        }
        path.lineTo(stroke.last.dx, stroke.last.dy);
        canvas.drawPath(path, erasePaint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScratchPaintLayer oldDelegate) => true;
}
