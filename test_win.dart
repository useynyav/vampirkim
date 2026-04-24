void main() {
  var data = {
    'uid1': {'cevap': 45, 'dogru': true, 'zaman': 100},
    'uid2': {'cevap': 45, 'dogru': true, 'zaman': 200},
    'uid3': {'cevap': 45, 'dogru': true, 'zaman': 150},
  };
  
  List<String> shield_kazananlar = [];
  data.forEach((uid, veri) {
    if (veri is Map && veri['cevap'] == 45 && veri['dogru'] == true) {
      shield_kazananlar.add(uid);
    }
  });
  
  int shield_sayisi = 2;
  List<String> final_kazananlar = shield_kazananlar.take(shield_sayisi).toList();
  
  var updateMap = Map.fromIterable(final_kazananlar, key: (id) => id, value: (id) => true);
  print(updateMap);
}
