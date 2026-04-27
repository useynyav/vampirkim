import 'package:flutter/material.dart';

class WebHomePage extends StatelessWidget {
  const WebHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1F1109),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'VAMPİR KİM',
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[900],
                  letterSpacing: 4,
                  shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                ),
              ),
              SizedBox(height: 20),
              Container(
                width: 600,
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.brown[900]!.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.amber[800]!, width: 2),
                ),
                child: Column(
                  children: [
                    Icon(Icons.phone_android, size: 80, color: Colors.amber[100]),
                    SizedBox(height: 20),
                    Text(
                      'Bu oyun mobil deneyim için tasarlanmıştır!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Arkadaşlarınızla yan yana veya uzaktan en iyi "Vampir Köylü" deneyimini yaşamak için oyuna telefonunuzdan giriş yapın.\n\nMobil uygulamamızı indirin veya telefonunuzun tarayıcısından sitemize girin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.grey[300]),
                    ),
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildFeatureItem(Icons.group, 'Çok Oyunculu'),
                        _buildFeatureItem(Icons.games, 'Mini Oyunlar'),
                        _buildFeatureItem(Icons.security, 'Gerçek Zamanlı'),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, size: 40, color: Colors.amber[600]),
        SizedBox(height: 8),
        Text(text, style: TextStyle(color: Colors.amber[100], fontWeight: FontWeight.bold)),
      ],
    );
  }
}
