import 'dart:io';

void main() {
  var file = File('lib/main.dart');
  var content = file.readAsStringSync();

  var oldBlock = """    } else if (secilenOyun == 3) {
      _odaRef.child('shield_oyunu').set({
        'tip': 'iksir',
        'basladi': true,
        'basladi_zaman': ServerValue.timestamp,
        'cevaplar': {},
      });
    } else {""";

  var newBlock = """    } else if (secilenOyun == 3) {
      await _shield_iksir_oyunu_baslat(oyuncular, ayarlar);
    } else {""";

  content = content.replaceFirst(oldBlock, newBlock);

  var iksirBaslatFunction = """

    // ==================== SHIELD İKSİR OYUNU ====================
    Future<void> _shield_iksir_oyunu_baslat(Map oyuncular, Map ayarlar) async {
      if (!widget.benKurucuMuyum) return;

      Map<String, dynamic> shieldSifirla = {};
      oyuncular.forEach((uid, data) {
        if ((data['yasiyor_mu'] ?? false) && (data['oyunda_mi'] ?? false)) {
          shieldSifirla['oyuncular/\$uid/shield_var'] = false;
          shieldSifirla['oyuncular/\$uid/shield_kazandi'] = false;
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
        for (String uid in final_kazananlar) {
          guncellemeler['oyuncular/\$uid/shield_var'] = true;
          guncellemeler['oyuncular/\$uid/shield_kazandi'] = true;
        }
        
        Map<String, bool> obj = {};
        for(var w in final_kazananlar) obj[w] = true;
        guncellemeler['shield_kazananlar'] = obj;

        List<String> kazananIsimler = final_kazananlar.map((e) {
          var o = oyuncular[e];
          return o != null ? o['isim'].toString() : 'Bilinmeyen';
        }).toList();

        guncellemeler['sonuc_mesaji'] = "\u{1F6E1} SHIELD KAZANMA: \${kazananIsimler.join(', ')}";
      } else {
        guncellemeler['sonuc_mesaji'] = "\u{1F6E1} SHIELD KAZANMA: Kimse başarılı olamadı.";
      }
      
      await _odaRef.update(guncellemeler);
      
      await Future.delayed(Duration(seconds: 4));
      
      await _odaRef.child('shield_oyunu').remove();
      await _odaRef.child('shield_kazananlar').remove();
      await _odaRef.child('sonuc_mesaji').remove();
      
      await _asamayaGec('gece');
    }
""";

  content = content.replaceFirst(
    "Future<void> _shield_hesaplama_oyunu_baslat",
    iksirBaslatFunction + "\n    Future<void> _shield_hesaplama_oyunu_baslat"
  );

  file.writeAsStringSync(content);
}
