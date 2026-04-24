import 'dart:io';

void main() {
  var file = File('lib/main.dart');
  var content = file.readAsStringSync();

  content = content.replaceAll(
    "'Shield Oyun Seçimli Başlat (5 Saniye Oylama)'",
    "'Oyun Seçimi İçin Oylama Yap'"
  );

  content = content.replaceAll(
    "Widget _buildShieldOyunSecimEkrani(Map shieldOyunuSecim, String benimUid)",
    "Widget _buildShieldOyunSecimEkrani(Map shieldOyunuSecim, String benimUid, Map ayarlar)"
  );
  
  content = content.replaceAll(
    "anaIcerik = _buildShieldOyunSecimEkrani(shieldOyunuSecim, widget.benimUid);",
    "anaIcerik = _buildShieldOyunSecimEkrani(shieldOyunuSecim, widget.benimUid, ayarlar);"
  );

  // Re-write UI logic directly
  content = content.replaceAll(
    "int kalanSaniye = 5;",
    "bool oylamaAcik = ayarlar['shield_secimli_oyun'] ?? false;\n      if (!oylamaAcik && !widget.benKurucuMuyum) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.hourglass_empty, size: 80, color: Colors.orange[300]), SizedBox(height: 20), Text('ODA KURUCUSU OYUN SEÇİYOR', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange[300]), textAlign: TextAlign.center), SizedBox(height: 16), Text('Lütfen bekleyin...', style: TextStyle(fontSize: 16, color: Colors.white))]));\n      int kalanSaniye = 8;"
  );

  content = content.replaceAll(
    "((DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000).clamp(0, 5);",
    "((DateTime.now().millisecondsSinceEpoch - baslangic) ~/ 1000).clamp(0, 8);"
  );

  content = content.replaceAll(
    "kalanSaniye = 5 - gecen;",
    "kalanSaniye = 8 - gecen;"
  );

  content = content.replaceAll(
    "Text('Hangi oyunu oynamak istersiniz?', style: TextStyle(fontSize: 14, color: Colors.grey[400])),",
    "Text(oylamaAcik ? 'Hangi oyunu oynamak istersiniz?' : 'Bir oyun seçin (Sadece Kurucu)', style: TextStyle(fontSize: 14, color: Colors.grey[400])),\n                if (oylamaAcik)"
  );

  content = content.replaceAll(
    "await _odaRef.child('shield_oyun_secim/secimler/\$benimUid').set(oyun['no']);",
    "if (oylamaAcik) { await _odaRef.child('shield_oyun_secim/secimler/\$benimUid').set(oyun['no']); } else { await _odaRef.child('shield_oyun_secim/kurucu_secimi').set(oyun['no']); }"
  );

  // Remove Navigator since it's now controlled differently if needed. Actually we want host to select it.
  content = content.replaceAll(
    "if (oyun['no'] == 3) {\n                                  Navigator.push(context, MaterialPageRoute(builder: (context) => IksirKaynatmaOyunu()));\n                                } else {\n                                  await _odaRef.child('shield_oyun_secim/secimler/\$benimUid').set(oyun['no']);\n                                }",
    "if (oylamaAcik) { await _odaRef.child('shield_oyun_secim/secimler/\$benimUid').set(oyun['no']); } else { await _odaRef.child('shield_oyun_secim/kurucu_secimi').set(oyun['no']); }"
  );

  // Now update _shield_oyunu_sec
  var oldSecStr = '''  Future<void> _shield_oyunu_sec(Map oyuncular, Map ayarlar) async {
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

    bool secimliOyunAcik = ayarlar['shield_secimli_oyun'] ?? false;
    if (!secimliOyunAcik) {
      // Eğer seçim kapalıysa, direkt matematik/hesaplama oyununu başlatıyor gibi devam et
      await _shield_hesaplama_oyunu_baslat(oyuncular, ayarlar);
      return;
    }''';

  var newSecStr = '''  Future<void> _shield_oyunu_sec(Map oyuncular, Map ayarlar) async {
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

    bool secimliOyunAcik = ayarlar['shield_secimli_oyun'] ?? false;
    
    // Seçim ekranını başlat
    await _odaRef.child('shield_oyun_secim').set({
      'basladi': true,
      'basladi_zaman': ServerValue.timestamp,
      'secimler': {},
    });

    int secilenOyun = -1;
    
    if (secimliOyunAcik) {
      // Oylama modu: 8 saniye bekle
      await Future.delayed(Duration(seconds: 8));

      var secimSnapshot = await _odaRef.child('shield_oyun_secim/secimler').get();
      Map secimler = secimSnapshot.value as Map? ?? {};
      
      if (secimler.isEmpty) {
         import 'dart:math';
         secilenOyun = Random().nextInt(4); // 0, 1, 2, 3 arasından birini seç
      } else {
        Map<int, int> oyunOylari = {};
        secimler.forEach((kid, oyunNo) {
          oyunOylari[oyunNo] = (oyunOylari[oyunNo] ?? 0) + 1;
        });
        
        int maxOy = oyunOylari.values.reduce((a, b) => a > b ? a : b);
        
        // Eşit oyları bul
        List<int> adaylar = [];
        oyunOylari.forEach((oyunNo, oy) {
          if (oy == maxOy) adaylar.add(oyunNo);
        });
        
        if (adaylar.length > 1) {
          import 'dart:math';
          secilenOyun = adaylar[Random().nextInt(adaylar.length)];
        } else {
          secilenOyun = adaylar.first;
        }
      }
    } else {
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
      if (secilenOyun == -1) secilenOyun = 0; // Zaman aşımı olursa 0 başlat
    }
    
    // Seçim ekranını temizle
    await _odaRef.child('shield_oyun_secim').remove();

    print("SEÇİLEN OYUN: \$secilenOyun");
    
    if (secilenOyun == 0) {
      await _shield_hesaplama_oyunu_baslat(oyuncular, ayarlar);
    } else if (secilenOyun == 1) {
      await _shield_kazima_oyunu_baslat(oyuncular, ayarlar);
    } else if (secilenOyun == 3) {
      _odaRef.child('shield_oyunu').set({
        'tip': 'iksir',
        'basladi': true,
        'basladi_zaman': ServerValue.timestamp,
        'cevaplar': {},
      });
    } else {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("🚀 Bu oyun yakında gelecek!"), duration: Duration(seconds: 3)));
       await _asamayaGec('gece');
    }
''';

  content = content.replaceFirst(oldSecStr, "REPLACEMENT_TEMP_MARKER12345");
  content = content.replaceFirst(
'''    // Seçim ekranını başlat
    await _odaRef.child('shield_oyun_secim').set({
      'basladi': true,
      'basladi_zaman': ServerValue.timestamp,
      'secimler': {},
    });

    // 5 saniye bekle
    await Future.delayed(Duration(seconds: 5));

    // Seçimleri oku
    var secimSnapshot = await _odaRef.child('shield_oyun_secim/secimler').get();
    Map secimler = secimSnapshot.value as Map? ?? {};

    // En çok oy alan oyunu belirle
    Map<int, int> oyunOylari = {};
    secimler.forEach((kid, oyunNo) {
      oyunOylari[oyunNo] = (oyunOylari[oyunNo] ?? 0) + 1;
    });

    int secilenOyun = 0; // Default hesaplama
    if (oyunOylari.isNotEmpty) {
      int maxOy = oyunOylari.values.reduce((a, b) => a > b ? a : b);
      secilenOyun = oyunOylari.entries.firstWhere((e) => e.value == maxOy).key;
    }

    print("SEÇİLEN OYUN: \$secilenOyun");

    // Seçim ekranını temizle
    await _odaRef.child('shield_oyun_secim').remove();

    // Seçilen oyunu başlat
    if (secilenOyun == 0) {
      await _shield_hesaplama_oyunu_baslat(oyuncular, ayarlar);
    } else if (secilenOyun == 1) {
      await _shield_kazima_oyunu_baslat(oyuncular, ayarlar);
    } else {
      // Yakında oyunları
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("🚀 Bu oyun yakında gelecek!"), duration: Duration(seconds: 3)));
      await _asamayaGec('gece');
    }''', 
    ""
  );

  content = content.replaceFirst("REPLACEMENT_TEMP_MARKER12345", newSecStr);

  file.writeAsStringSync(content);
}
