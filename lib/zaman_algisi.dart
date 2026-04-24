import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

// TEST ETMEK İÇİN SADECE BU DOSYAYI ÇALIŞTIRIN: flutter run -t lib/zaman_algisi.dart
void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(body: ZamanAlgisiOyunu(isTestMode: true)),
    ),
  );
}

class ZamanAlgisiOyunu extends StatefulWidget {
  final DatabaseReference? odaRef;
  final String? benimUid;
  final bool isTestMode;

  ZamanAlgisiOyunu({this.odaRef, this.benimUid, this.isTestMode = false});

  @override
  _ZamanAlgisiOyunuState createState() => _ZamanAlgisiOyunuState();
}

class _ZamanAlgisiOyunuState extends State<ZamanAlgisiOyunu> {
  DateTime? _baslangicZamani;
  Timer? _ekranGuncellemeTimer;
  Timer? _otomatikDurmaTimer;
  double _gecenSureMs = 0;
  bool _oyunBasladi = false;
  bool _oyunBitti = false;

  final double _hedefZamanSaniye = 5.0;
  final double _gizlenmeZamaniSaniye = 2.0;

  @override
  void initState() {
    super.initState();
    _oyunuBaslat();
  }

  void _oyunuBaslat() {
    setState(() {
      _baslangicZamani = DateTime.now();
      _oyunBasladi = true;
      _oyunBitti = false;
      _gecenSureMs = 0;
    });

    _ekranGuncellemeTimer = Timer.periodic(Duration(milliseconds: 16), (timer) {
      if (_baslangicZamani != null && !_oyunBitti) {
        setState(() {
          _gecenSureMs = DateTime.now().difference(_baslangicZamani!).inMilliseconds.toDouble();
        });
      }
    });

    // En fazla 10 saniye bekle, basmazsa otomatik ceza kes (örneğin 10 saniye).
    _otomatikDurmaTimer = Timer(Duration(seconds: 10), () {
      if (!_oyunBitti) {
        _zamanHedeftenSapmaHesapla(10000.0);
      }
    });
  }

  void _durdurButonunaBasildi() {
    if (!_oyunBasladi || _oyunBitti) return;

    _otomatikDurmaTimer?.cancel();
    double suAnGecen = DateTime.now().difference(_baslangicZamani!).inMilliseconds.toDouble();
    _zamanHedeftenSapmaHesapla(suAnGecen);
  }

  void _zamanHedeftenSapmaHesapla(double yakalananSureMs) async {
    _ekranGuncellemeTimer?.cancel();
    setState(() {
      _gecenSureMs = yakalananSureMs;
      _oyunBitti = true;
    });

    double hedefMs = _hedefZamanSaniye * 1000;
    double farkMs = (yakalananSureMs - hedefMs).abs();

    if (!widget.isTestMode && widget.odaRef != null && widget.benimUid != null) {
      await widget.odaRef!.child('shield_oyunu/cevaplar/${widget.benimUid}').set({
        'fark_ms': farkMs,
        'zaman': ServerValue.timestamp,
      });
    }
  }

  @override
  void dispose() {
    _ekranGuncellemeTimer?.cancel();
    _otomatikDurmaTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double gosterilecekSaniye = _gecenSureMs / 1000.0;

    // Oyun bittiğiyse (sonucu görüyoruz) ya da 2 saniyenin altındaysak süreyi göster, değilse "???"
    bool sureyiGoster = _oyunBitti || gosterilecekSaniye <= _gizlenmeZamaniSaniye;

    return Container(
      color: Color(0xFF1A1A1A),
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'HEDEF: 5.00 SANİYE',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.amberAccent, letterSpacing: 2),
          ),
          SizedBox(height: 16),
          Text(
            'Kronometre 2 saniye sonra kaybolacak!\nTam 5\'te durdur!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[400]),
          ),
          SizedBox(height: 60),
          Container(
            padding: EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: Color(0xFF2C2C2E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: sureyiGoster ? Colors.cyanAccent : Colors.redAccent.withOpacity(0.5), width: 2),
              boxShadow: [
                BoxShadow(
                  color: sureyiGoster ? Colors.cyan.withOpacity(0.2) : Colors.red.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Text(
              sureyiGoster ? gosterilecekSaniye.toStringAsFixed(2) : '?.??',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 80,
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                color: sureyiGoster ? Colors.white : Colors.redAccent,
              ),
            ),
          ),
          SizedBox(height: 60),

          if (_oyunBitti) ...[
            Text(
              'SONUÇ',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orangeAccent),
            ),
            SizedBox(height: 8),
            Text(
              'Kronometreyi ${gosterilecekSaniye.toStringAsFixed(2)} saniyede durdurdun!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.white70),
            ),
            SizedBox(height: 16),
            if (widget.isTestMode)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[700],
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _oyunuBaslat,
                child: Text(
                  'TETİKLE/YENİDEN DENE',
                  style: TextStyle(fontSize: 20, color: Colors.black87, fontWeight: FontWeight.bold),
                ),
              )
            else
              Text(
                'Diğer oyuncuların sonuçları bekleniyor...',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.cyan, fontSize: 16),
              ),
          ] else ...[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: EdgeInsets.symmetric(vertical: 24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 8,
              ),
              onPressed: _durdurButonunaBasildi,
              child: Text(
                'DURDUR!',
                style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
