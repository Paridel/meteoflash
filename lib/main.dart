import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'config/api_config.dart';
import 'dart:convert';

void main() {
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Météo Flash',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: PrevisionInterface(),
    );
  }
}

class PrevisionInterface extends StatefulWidget {
  const PrevisionInterface({super.key});

  @override
  State<PrevisionInterface> createState() => _PrevisionInterfaceState();
}

class _PrevisionInterfaceState extends State<PrevisionInterface> {
  final TextEditingController _villeController = TextEditingController();

  bool _isLoading = false;
  Map<String, dynamic>? _DonneesMeteo;

  Future<void> _RecupererDonnees() async {
    setState(() {
      _isLoading = true;
      _DonneesMeteo = null;
    });

    final String ville = _villeController.text.trim();
    if (ville.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final String _apiKey = ApiConfig.openWeatherApiKey;
    final String url =
        'https://api.openweathermap.org/data/2.5/weather?q=$ville&appid=$_apiKey&units=metric&lang=fr';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        setState(() {
          print('JSONData : ${response.body}');
          _DonneesMeteo = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _DonneesMeteo = null;
          _isLoading = false;
          print('JSONDataError : ${response.body}');
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur : ${json.decode(response.body)['message'] ?? "Ville introuvable"}',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _DonneesMeteo = null;
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur réseau ou serveur indisponible.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Météo Flash')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Entrez une ville',
              style: TextStyle(fontSize: 16, color: Colors.deepPurple),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _villeController,
              decoration: const InputDecoration(
                hintText: 'Ex: Brazzaville, Dakar, Rabat...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _RecupererDonnees(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _RecupererDonnees,
              child: const Text('Obtenir la météo'),
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_DonneesMeteo != null)
              DonneesMeteoWidget(donneesMeteo: _DonneesMeteo!)
            else
              const Text(
                'Aucune donnée météo disponible.',
                style: TextStyle(color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}

class DonneesMeteoWidget extends StatelessWidget {
  final Map<String, dynamic> donneesMeteo;

  const DonneesMeteoWidget({super.key, required this.donneesMeteo});

  @override
  Widget build(BuildContext context) {
    final temp = donneesMeteo['main']['temp'] as double;
    final humidite = donneesMeteo['main']['humidity'];
    final vitesseVent = donneesMeteo['wind']['speed'];
    final ville = donneesMeteo['name'];
    final description = donneesMeteo['weather'][0]['description'] as String;
    final weatherMain = donneesMeteo['weather'][0]['main'] as String;

    final icone = obtenirIconeMeteo(weatherMain, temp);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              ville,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Icon(icone, size: 80, color: Theme.of(context).primaryColor),
            const SizedBox(height: 12),
            Text(
              'Température : ${temp.toStringAsFixed(2)}°C',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Description : $description',
              style: const TextStyle(fontSize: 16, color: Colors.deepPurple),
            ),
            SizedBox(height: 15),

            // Informations supplémentaires
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Icon(Icons.water_drop, color: Colors.blue),
                    SizedBox(height: 5),
                    Text('Humidité'),
                    Text('$humidite%', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  children: [
                    Icon(Icons.air, color: Colors.grey),
                    SizedBox(height: 5),
                    Text('Vent'),
                    Text('${vitesseVent.toStringAsFixed(1)} m/s',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

IconData obtenirIconeMeteo(String weatherMain, double temperature) {
  switch (weatherMain.toLowerCase()) {
    case 'clear':
      return temperature > 25 ? Icons.wb_sunny : Icons.brightness_5;
    case 'clouds':
      return Icons.cloud;
    case 'rain':
      return Icons.umbrella;
    case 'drizzle':
      return Icons.opacity;
    case 'thunderstorm':
      return Icons.flash_on;
    case 'snow':
      return Icons.ac_unit;
    case 'mist':
    case 'fog':
    case 'haze':
    case 'smoke':
    case 'dust':
    case 'sand':
    case 'ash':
    case 'squall':
    case 'tornado':
      return Icons.blur_on;
    default:
      return Icons.help;
  }
}