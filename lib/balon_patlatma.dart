import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

// TEST ETMEK İÇİN SADECE BU DOSYAYI ÇALIŞTIRIN: flutter run -t lib/balon_patlatma.dart
void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(body: BalonPatlatmaOyunu(isTestMode: true)),
    ),
  );
}

class BalonPatlatmaOyunu extends StatefulWidget {
  final DatabaseReference? odaRef;
  final String? benimUid;
  final bool isTestMode;

  BalonPatlatmaOyunu({this.odaRef, this.benimUid, this.isTestMode = false});

  @override
  _BalonPatlatmaOyunuState createState() => _BalonPatlatmaOyunuState();
}

class Balloon {
  final String id;
  double x;
  double y;
  double size;
  Color color;

  Balloon({required this.id, required this.x, required this.y, required this.size, required this.color});
}

class _BalonPatlatmaOyunuState extends State<BalonPatlatmaOyunu> {
  int _puan = 0;
  int _kalanSure = 10;
  Timer? _oyunTimer;
  Timer? _balonTimer;
  List<Balloon> _balonlar = [];
  final Random _rnd = Random();
  bool _oyunBitti = false;

  @override
  void initState() {
    super.initState();
    _oyunuBaslat();
  }

  void _oyunuBaslat() {
    // 1 saniyelik genel sayaç
    _oyunTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_kalanSure > 0) {
          _kalanSure--;
          if (_kalanSure == 0) {
            _oyunBitir();
          }
        }
      });
    });

    // Balon oluşturma döngüsü
    _balonerOlustur();
  }

  void _balonerOlustur() {
    if (_oyunBitti) return;

    int gecenSure = 10 - _kalanSure;

    // 3. saniyeden sonra çoklu balon ve daha hızlı çıkış
    int delayMs = gecenSure >= 3 ? 300 : 700;

    _balonTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!_oyunBitti) {
        // 6. saniyeden sonra balonlar 500ms ekranda durur, öncesi 1000ms
        int kaybolmaSuresi = gecenSure >= 6 ? 500 : 1000;
        _yeniBalonEkle(gecenSure >= 3, kaybolmaSuresi);
        _balonerOlustur();
      }
    });
  }

  void _yeniBalonEkle(bool coklu, int kaybolmaSuresiMs) {
    double size = 60.0 + _rnd.nextInt(50); // 60-110 arası çap
    // Ekrandan dışarı taşmaması için güvenli x,y oranı: %15 ile %85 arası
    double x = _rnd.nextDouble() * 0.7 + 0.15;
    double y = _rnd.nextDouble() * 0.7 + 0.15;

    String id = DateTime.now().millisecondsSinceEpoch.toString() + _rnd.nextInt(1000).toString();

    Balloon yeniBalon = Balloon(
      id: id,
      x: x,
      y: y,
      size: size,
      color: Colors.primaries[_rnd.nextInt(Colors.primaries.length)],
    );

    setState(() {
      if (!coklu) {
        _balonlar.clear(); // Zorluğu düşükken ekranda tek balon olsun
      }
      _balonlar.add(yeniBalon);
    });

    // Belirlenen süre sonra bu balonu sil (Eğer hala duruyorsa)
    Timer(Duration(milliseconds: kaybolmaSuresiMs), () {
      if (mounted && !_oyunBitti) {
        setState(() {
          _balonlar.removeWhere((b) => b.id == id);
        });
      }
    });
  }

  void _balonPatlat(Balloon balon) {
    if (_oyunBitti) return;

    setState(() {
      _puan += 10;
      // Patlatılan balonu hemen sil
      _balonlar.removeWhere((b) => b.id == balon.id);
    });
  }

  void _oyunBitir() {
    _oyunBitti = true;
    _oyunTimer?.cancel();
    _balonTimer?.cancel();
    setState(() {
      _balonlar.clear();
    });

    if (!widget.isTestMode && widget.odaRef != null && widget.benimUid != null) {
      // Puanı veritabanına yaz
      widget.odaRef!.child('shield_oyunu/cevaplar/${widget.benimUid}').set({
        'puan': _puan,
        'zaman': ServerValue.timestamp, // Ne olur ne olmaz eşitlik durumu için eklenebilir
      });
    }
  }

  @override
  void dispose() {
    _oyunTimer?.cancel();
    _balonTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0xFF1A1A1A), // Karanlık arkaplan
      child: Stack(
        children: [
          // Puan ve Süre (Üst Kısım)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _kalanSure <= 3 ? Colors.red : Colors.white30),
                  ),
                  child: Text(
                    'Süre: $_kalanSure sn',
                    style: TextStyle(
                      fontSize: 20,
                      color: _kalanSure <= 3 ? Colors.redAccent : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.amber.withOpacity(0.5)),
                  ),
                  child: Text(
                    'Puan: $_puan',
                    style: TextStyle(fontSize: 20, color: Colors.amber, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Oyun Bittiğinde Gözüken Ekran
          if (_oyunBitti)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SÜRE BİTTİ!',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.orangeAccent),
                  ),
                  SizedBox(height: 20),
                  Text('Topladığın Puan', style: TextStyle(fontSize: 20, color: Colors.white70)),
                  Text('$_puan', style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Colors.amber)),
                  SizedBox(height: 30),
                  if (widget.isTestMode)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan,
                        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      ),
                      onPressed: () {
                        setState(() {
                          _puan = 0;
                          _kalanSure = 10;
                          _oyunBitti = false;
                        });
                        _oyunuBaslat();
                      },
                      child: Text(
                        'TESTİ TEKRARLA',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    )
                  else ...[
                    CircularProgressIndicator(color: Colors.cyan),
                    SizedBox(height: 16),
                    Text(
                      'Diğer oyuncuların sonuçları bekleniyor...',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ],
              ),
            ),

          // Balonların Ekrana Çizilmesi
          if (!_oyunBitti)
            ..._balonlar.map((balon) {
              return Positioned(
                left: MediaQuery.of(context).size.width * balon.x - (balon.size / 2),
                top: MediaQuery.of(context).size.height * balon.y - (balon.size / 2),
                child: GestureDetector(
                  onTapDown: (_) => _balonPatlat(balon),
                  child: Container(
                    width: balon.size,
                    height: balon.size,
                    decoration: BoxDecoration(
                      color: balon.color,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: balon.color.withOpacity(0.6), blurRadius: 15, spreadRadius: 2)],
                    ),
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }
}
