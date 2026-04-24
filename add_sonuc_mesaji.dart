import 'dart:io';

void main() {
  var file = File('lib/main.dart');
  var text = file.readAsStringSync();

  // Patching Hesaplama
  var oldC = '''    List<String> final_kazananlar = dogruCevaplayanlar.take(shield_sayisi).map((e) => e['uid'] as String).toList();

    Map<String, dynamic> guncellemeler = {};
    for (String id in final_kazananlar) {
      guncellemeler['oyuncular/\$id/shield_var'] = true;
      guncellemeler['oyuncular/\$id/shield_kazandi'] = true;
    }

    if (guncellemeler.isNotEmpty) {
      await _odaRef.update(guncellemeler);
    }

    await _odaRef
        .child('shield_kazananlar')
        .set(Map.fromIterable(final_kazananlar, key: (id) => id, value: (id) => true));

    await Future.delayed(Duration(seconds: 5));

    await _odaRef.child('shield_kazananlar').remove();
    await _odaRef.child('shield_oyunu').update({'basladi': false});''';

  var newC = '''    List<String> final_kazananlar = dogruCevaplayanlar.take(shield_sayisi).map((e) => e['uid'] as String).toList();

    Map<String, dynamic> guncellemeler = {};
    if (final_kazananlar.isNotEmpty) {
      Map<String, bool> kazananlarMap = {};
      for (String id in final_kazananlar) {
        guncellemeler['oyuncular/\$id/shield_var'] = true;
        guncellemeler['oyuncular/\$id/shield_kazandi'] = true;
        kazananlarMap[id] = true;
      }
      guncellemeler['shield_kazananlar'] = kazananlarMap;
      
      List<String> isimler = final_kazananlar.map((e) => oyuncular[e]?['isim']?.toString() ?? 'Biri').toList();
      guncellemeler['sonuc_mesaji'] = "\u{1F6E1} SHIELD KAZANANLA(A)R: \${isimler.join(', ')}";
    } else {
      guncellemeler['sonuc_mesaji'] = "\u{1F6E1} SHIELD KAZANAN OLMADI.";
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 5));

    await _odaRef.child('shield_kazananlar').remove();
    await _odaRef.child('sonuc_mesaji').remove();
    await _odaRef.child('shield_oyunu').remove();''';

  text = text.replaceFirst(oldC, newC);
  
  // Patching Kazima (which is identical)
  text = text.replaceFirst(oldC, newC);

  file.writeAsStringSync(text);
}
