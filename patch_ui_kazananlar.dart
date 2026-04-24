import 'dart:io';

void main() {
  var file = File('lib/main.dart');
  var content = file.readAsStringSync();

  var block1 = "bool dogruCevapVerdimMi = false;";
  var newBlock1 = '''            List<String> kazananIsimlerTumu = [];
            if (sonuclarAciklandi && (odaVerisi['shield_kazananlar'] is Map)) {
              (odaVerisi['shield_kazananlar'] as Map).keys.forEach((kid) {
                var o = oyuncular[kid];
                if (o != null) {
                  kazananIsimlerTumu.add(o['isim'].toString());
                }
              });
            }
            
            bool dogruCevapVerdimMi = false;''';

  content = content.replaceFirst(block1, newBlock1);

  var block2 = '''                        Text(
                          'Sonuçlar hesaplandı... Hemen gece başlayacak',
                          style: TextStyle(fontSize: 13, color: Colors.amber[300], fontStyle: FontStyle.italic),
                        ),''';
                        
  var newBlock2 = '''                        if (kazananIsimlerTumu.isNotEmpty) ...[
                          SizedBox(height: 10),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(color: Colors.amber[900], borderRadius: BorderRadius.circular(8)),
                            child: Text(
                              'Kazanan(lar): \${kazananIsimlerTumu.join(", ")}',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            )
                          ),
                        ],
                        SizedBox(height: 10),
                        Text(
                          'Sonuçlar hesaplandı... Hemen gece başlayacak',
                          style: TextStyle(fontSize: 13, color: Colors.amber[300], fontStyle: FontStyle.italic),
                        ),''';

  content = content.replaceFirst(block2, newBlock2);
  
  file.writeAsStringSync(content);
}
