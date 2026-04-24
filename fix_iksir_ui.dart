import 'dart:io';

void main() {
  var file = File('lib/main.dart');
  var content = file.readAsStringSync();

  var oldBlock = '''          } else if (shieldOyunuAktif && yasiyorMuyum && !benCevapVerdimMi) {
            String oyunTipi = shieldOyunu['tip'] ?? 'matematik';

            if (oyunTipi == 'kazima') {''';

  var newBlock = '''          } else if (shieldOyunuAktif && yasiyorMuyum && !benCevapVerdimMi) {
            String oyunTipi = shieldOyunu['tip'] ?? 'matematik';

            if (oyunTipi == 'iksir') {
              anaIcerik = IksirKaynatmaOyunu(
                onFinished: (bool kazandi) async {
                  int baslangic = shieldOyunu['basladi_zaman'] as int? ?? DateTime.now().millisecondsSinceEpoch;
                  await _odaRef.child('shield_oyunu/cevaplar/\${widget.benimUid}').set({
                    'dogru': kazandi,
                    'cevap': kazandi ? 1 : 0, 
                    'zaman': DateTime.now().millisecondsSinceEpoch - baslangic,
                  });
                },
              );
            } else if (oyunTipi == 'kazima') {''';

  content = content.replaceFirst(oldBlock, newBlock);

  file.writeAsStringSync(content);
}
