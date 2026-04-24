import 'dart:async';
import 'package:flutter/material.dart';

class IksirKaynatmaOyunu extends StatefulWidget {
  final Function(bool kazandi)? onFinished;

  IksirKaynatmaOyunu({this.onFinished});

  @override
  _IksirKaynatmaOyunuState createState() => _IksirKaynatmaOyunuState();
}

class _IksirKaynatmaOyunuState extends State<IksirKaynatmaOyunu> {
  int _tiklamaSayisi = 0;
  int _kalanSure = 5; // 5 Saniyelik süre
  final int _hedefTiklama = 20; // Kazanmak için gereken tıklama sayısı
  Timer? _zamanlayici;
  bool _oyunBasladi = false;
  bool _oyunBitti = false;
  bool _kazandiMi = false;

  void _oyunuBaslat() {
    setState(() {
      _oyunBasladi = true;
      _tiklamaSayisi = 0;
      _kalanSure = 5;
      _oyunBitti = false;
      _kazandiMi = false;
    });

    _zamanlayici = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_kalanSure > 0) {
          _kalanSure--;
        } else {
          _oyunuBitir();
        }
      });
    });
  }

  void _kazanaTikla() {
    if (!_oyunBasladi || _oyunBitti) return;

    setState(() {
      _tiklamaSayisi++;
      // Süre bitmeden hedefe ulaştıysa anında kazanır
      if (_tiklamaSayisi >= _hedefTiklama) {
        _kazandiMi = true;
        _oyunuBitir();
      }
    });
  }

  void _oyunuBitir() {
    _zamanlayici?.cancel();
    setState(() {
      _oyunBasladi = false;
      _oyunBitti = true;
    });
  }

  @override
  void dispose() {
    _zamanlayici?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Kazanın doluluk oranını hesaplıyoruz (0.0 ile 1.0 arası)
    double dolulukOrani = _tiklamaSayisi / _hedefTiklama;
    if (dolulukOrani > 1.0) dolulukOrani = 1.0;

    return Scaffold(
      backgroundColor: Color(0xFF141414), // Koyu arka plan
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "İKSİRİ KAYNAT!",
              style: TextStyle(color: Colors.orangeAccent, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            SizedBox(height: 10),
            Text(
              "Kalkan için 5 saniyede $_hedefTiklama kez tıkla",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            SizedBox(height: 40),

            // Süre Göstergesi
            Text(
              "00:0$_kalanSure",
              style: TextStyle(
                color: _kalanSure <= 2 ? Colors.red : Colors.white,
                fontSize: 50,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 40),

            // OYUN DURUMLARI
            if (!_oyunBasladi && !_oyunBitti)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF8B0000), // Koyu kırmızı buton
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _oyunuBaslat,
                child: Text("BAŞLA", style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
              )
            else if (_oyunBasladi)
              GestureDetector(
                onTap: _kazanaTikla,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Kazan Arka Planı (Boş)
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                        border: Border.all(color: Colors.orangeAccent, width: 3),
                      ),
                    ),
                    // İçindeki Sıvı (Tıkladıkça yükselir)
                    AnimatedContainer(
                      duration: Duration(milliseconds: 100),
                      width: 180,
                      height: 180 * dolulukOrani,
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.withOpacity(0.8),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(90)),
                      ),
                    ),
                    // Tıklama Sayısı Metni
                    Positioned(
                      bottom: 70,
                      child: Text(
                        "$_tiklamaSayisi",
                        style: TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              )
            else if (_oyunBitti)
              Column(
                children: [
                  Text(
                    _kazandiMi ? "KALKAN AKTİF!" : "İKSİR TAŞTI!",
                    style: TextStyle(
                      color: _kazandiMi ? Colors.greenAccent : Colors.redAccent,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white24,
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    onPressed: () {
                      // Sonucu asıl oyun ekranına döndürüyoruz (true veya false)
                      if (widget.onFinished != null) {
                        widget.onFinished!(_kazandiMi);
                      } else {
                        Navigator.pop(context, _kazandiMi);
                      }
                    },
                    child: Text("Odaya Dön", style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
