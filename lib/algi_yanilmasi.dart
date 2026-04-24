import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

// TEST ETMEK İÇİN SADECE BU DOSYAYI ÇALIŞTIRIN: flutter run -t lib/algi_yanilmasi.dart
void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(body: AlgiYanilmasiOyunu(isTestMode: true)),
    ),
  );
}

class AlgiYanilmasiOyunu extends StatefulWidget {
  final DatabaseReference? odaRef;
  final String? benimUid;
  final bool isTestMode;

  AlgiYanilmasiOyunu({this.odaRef, this.benimUid, this.isTestMode = false});

  @override
  _AlgiYanilmasiOyunuState createState() => _AlgiYanilmasiOyunuState();
}

class _AlgiYanilmasiOyunuState extends State<AlgiYanilmasiOyunu> {
  final List<Map<String, dynamic>> _renkler = [
    {'isim': 'KIRMIZI', 'renk': Colors.redAccent},
    {'isim': 'MAVİ', 'renk': Colors.blueAccent},
    {'isim': 'YEŞİL', 'renk': Colors.greenAccent},
    {'isim': 'SARI', 'renk': Colors.yellowAccent},
    {'isim': 'TURUNCU', 'renk': Colors.orangeAccent},
    {'isim': 'MOR', 'renk': Colors.purpleAccent},
    {'isim': 'PEMBE', 'renk': Colors.pinkAccent},
    {'isim': 'BEYAZ', 'renk': Colors.white},
  ];

  final Random _rnd = Random();

  int _aktifSoruIndex = 0;
  final int _toplamSoruSayisi = 5;

  Map<String, dynamic> _guncelSoru = {};
  List<Map<String, dynamic>> _guncelSiklar = [];

  int _dogruSayisi = 0;
  int _yanlisSayisi = 0;

  DateTime? _baslangicZamani;
  Timer? _animasyonTimer;
  Timer? _maxSureTimer;

  bool _oyunBitti = false;
  String _cezaMesaji = '';
  int _kalanMaksSure = 10; // Maksimum 10 saniye
  int _gecenBaseSureMs = 0;

  @override
  void initState() {
    super.initState();
    _yeniSoruUret();
    _baslangicZamani = DateTime.now();
    _maxSureTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_kalanMaksSure > 0) {
          _kalanMaksSure--;
        }
        if (_kalanMaksSure == 0 && !_oyunBitti) {
          _oyunuBitir(timeout: true);
        }
      });
    });
  }

  @override
  void dispose() {
    _animasyonTimer?.cancel();
    _maxSureTimer?.cancel();
    super.dispose();
  }

  void _yeniSoruUret() {
    var yaziMetni = _renkler[_rnd.nextInt(_renkler.length)];
    var yaziRengi = _renkler[_rnd.nextInt(_renkler.length)];

    while (yaziMetni['isim'] == yaziRengi['isim']) {
      yaziRengi = _renkler[_rnd.nextInt(_renkler.length)];
    }

    _guncelSoru = {
      'gosterilen_metin': yaziMetni['isim'],
      'renk_nesnesi': yaziRengi,
      'gercek_renk_isim': yaziRengi['isim'],
    };

    Set<Map<String, dynamic>> secilenSiklar = {};
    secilenSiklar.add(yaziRengi);
    secilenSiklar.add(yaziMetni);

    while (secilenSiklar.length < 4) {
      secilenSiklar.add(_renkler[_rnd.nextInt(_renkler.length)]);
    }

    _guncelSiklar = secilenSiklar.toList();
    _guncelSiklar.shuffle(_rnd);
  }

  void _cevapKontrol(String secilenRenkIsmi) {
    if (_oyunBitti) return;

    if (secilenRenkIsmi == _guncelSoru['gercek_renk_isim']) {
      setState(() {
        _dogruSayisi++;
      });
    } else {
      setState(() {
        _yanlisSayisi++;
        _cezaMesaji = '+2 SN CEZA!';
      });

      _animasyonTimer?.cancel();
      _animasyonTimer = Timer(Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() {
            _cezaMesaji = '';
          });
        }
      });
    }

    _aktifSoruIndex++;
    if (_aktifSoruIndex >= _toplamSoruSayisi) {
      _oyunuBitir(timeout: false);
    } else {
      setState(() {
        _yeniSoruUret();
      });
    }
  }

  void _oyunuBitir({required bool timeout}) async {
    if (_oyunBitti) return;
    _maxSureTimer?.cancel();

    setState(() {
      _oyunBitti = true;
    });

    int islenmisSureMs;
    if (timeout) {
      islenmisSureMs = 10000;
    } else {
      islenmisSureMs = DateTime.now().difference(_baslangicZamani!).inMilliseconds;
    }
    _gecenBaseSureMs = islenmisSureMs;

    int bosSoru = _toplamSoruSayisi - (_dogruSayisi + _yanlisSayisi);
    int extraCezaGelsinMi = _yanlisSayisi * 2000 + bosSoru * 2000;

    int finalSkorMs = islenmisSureMs + extraCezaGelsinMi;

    if (!widget.isTestMode && widget.odaRef != null && widget.benimUid != null) {
      await widget.odaRef!.child('shield_oyunu/cevaplar/${widget.benimUid}').set({
        'toplam_sure_ms': finalSkorMs,
        'zaman': ServerValue.timestamp,
        'bittimi': true,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_oyunBitti) {
      int yanlisCezaSuresiMs = _yanlisSayisi * 2000;
      int bosSoru = _toplamSoruSayisi - (_dogruSayisi + _yanlisSayisi);
      int bosCezaSuresiMs = bosSoru * 2000;
      int gercekCezalarMs = yanlisCezaSuresiMs + bosCezaSuresiMs;
      double finalSkorSaniye = (_gecenBaseSureMs + gercekCezalarMs) / 1000;

      return Container(
        color: Color(0xFF1A0F08),
        alignment: Alignment.center,
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 80, color: Colors.greenAccent),
            SizedBox(height: 20),
            Text('TEST BİTTİ!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            SizedBox(height: 12),
            Text('Doğru Sayın: $_dogruSayisi', style: TextStyle(color: Colors.greenAccent, fontSize: 18)),
            Text('Yanlış Sayın: $_yanlisSayisi', style: TextStyle(color: Colors.redAccent, fontSize: 18)),
            SizedBox(height: 24),
            Text(
              'SONUÇ SKORUN:\n${finalSkorSaniye.toStringAsFixed(2)} Saniye',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.amberAccent),
            ),
            SizedBox(height: 30),
            Text('Diğer oyuncuların sonuçları bekleniyor...', style: TextStyle(color: Colors.white, fontSize: 16)),
            SizedBox(height: 24),
            if (widget.isTestMode)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _aktifSoruIndex = 0;
                    _dogruSayisi = 0;
                    _yanlisSayisi = 0;
                    _kalanMaksSure = 10;
                    _oyunBitti = false;
                    _cezaMesaji = '';
                    _yeniSoruUret();
                    _baslangicZamani = DateTime.now();
                    _maxSureTimer = Timer.periodic(Duration(seconds: 1), (timer) {
                      setState(() {
                        if (_kalanMaksSure > 0) _kalanMaksSure--;
                        if (_kalanMaksSure == 0 && !_oyunBitti) _oyunuBitir(timeout: true);
                      });
                    });
                  });
                },
                child: Text('YENİDEN TEST ET'),
              ),
          ],
        ),
      );
    }

    return Container(
      color: Color(0xFF1A0F08),
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Soru: ${_aktifSoruIndex + 1} / $_toplamSoruSayisi',
                style: TextStyle(fontSize: 18, color: Colors.white70, fontWeight: FontWeight.bold),
              ),
              Text(
                '$_kalanMaksSure Sn',
                style: TextStyle(
                  fontSize: 22,
                  color: _kalanMaksSure <= 3 ? Colors.redAccent : Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),

          AnimatedOpacity(
            opacity: _cezaMesaji.isNotEmpty ? 1.0 : 0.0,
            duration: Duration(milliseconds: 200),
            child: Container(
              height: 40,
              alignment: Alignment.center,
              child: Text(
                _cezaMesaji,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.redAccent),
              ),
            ),
          ),
          SizedBox(height: 20),

          Container(
            padding: EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: Color(0xFF2C2C2E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12, width: 2),
            ),
            child: Text(
              _guncelSoru['gosterilen_metin'],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                color: _guncelSoru['renk_nesnesi']['renk'],
              ),
            ),
          ),

          SizedBox(height: 48),

          Text(
            'Yukarıdaki kelimenin KELİME ANLAMINI değil,\nRENK ADINI Şıklardan Seç!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.white54, fontStyle: FontStyle.italic),
          ),

          SizedBox(height: 24),

          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.2,
              children:
                  _guncelSiklar.map((sik) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[800],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _cevapKontrol(sik['isim']),
                      child: Text(
                        sik['isim'],
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    );
                  }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
