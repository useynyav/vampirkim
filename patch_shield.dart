import 'dart:io';

void main() {
  var file = File('lib/main.dart');
  var content = file.readAsStringSync();
  
  var oldStr = '''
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
      guncellemeler['sonuc_mesaji'] = "🛡 SHIELD KAZANANLA(A)R: \${isimler.join(', ')}";
    } else {
      guncellemeler['sonuc_mesaji'] = "🛡 SHIELD KAZANAN OLMADI.";
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 5));

    await _odaRef.child('shield_kazananlar').remove();
    await _odaRef.child('sonuc_mesaji').remove();
    await _odaRef.child('shield_oyunu').remove();

    await _asamayaGec('gece');''';
    
  var newStr = '''
    Map<String, dynamic> guncellemeler = {};
    if (final_kazananlar.isNotEmpty) {
      Map<String, bool> kazananlarMap = {};
      for (String id in final_kazananlar) {
        guncellemeler['oyuncular/\$id/shield_var'] = true;
        guncellemeler['oyuncular/\$id/shield_kazandi'] = true;
        kazananlarMap[id] = true;
      }
      guncellemeler['shield_kazananlar'] = kazananlarMap;
    }

    await _odaRef.update(guncellemeler);

    await Future.delayed(Duration(seconds: 5));

    await _odaRef.child('shield_kazananlar').remove();
    await _odaRef.child('shield_oyunu').remove();

    await _asamayaGec('gece');''';

  content = content.replaceAll(oldStr, newStr);
  file.writeAsStringSync(content);
}
