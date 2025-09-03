import 'package:flutter/material.dart';
import 'weather_service.dart';
import 'package:weather_icons/weather_icons.dart';
import 'weather_icons_helper.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Map<String, dynamic>? _weatherData;
  String? _errorMessage;

  final WeatherService _weatherService = WeatherService();

  Future<void> _fetchWeatherData({required double latitude, required double longitude}) async {
    try {
      final data = await _weatherService.fetchWeather(latitude : latitude, longitude : longitude);
      setState(() {
        _weatherData = data;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _weatherData = null;
        _errorMessage = e.toString();
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🚀 Première ligne de boutons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _fetchWeatherData(latitude: 48.85341, longitude: 2.3488),
                  child: const Text("Paris"),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => _fetchWeatherData(latitude: 45.18524, longitude: 5.73171),
                  child: const Text("Campus Grenoble"),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => _fetchWeatherData(latitude: 45.76644, longitude: 4.83258),
                  child: const Text("Lyon"),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _fetchWeatherData(latitude: 43.60465, longitude: 3.87629),
                  child: const Text("Marseille"),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => _fetchWeatherData(latitude: 44.84122, longitude: -0.5800364),
                  child: const Text("Bordeaux"),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildBody(),
          ],
        ),
      ),
    );
  }



  Widget _buildBody() {
    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)));
    }

    if (_weatherData == null) {
      return const Center(child: Text("Cliquer sur une ville pour charger la météo"));
    }

    final hours = _weatherData!.keys
        .where((k) =>
    k != "request_state" &&
        k != "request_key" &&
        k != "message" &&
        k != "model_run" &&
        k != "source")
        .toList();

    if (hours.isEmpty) {
      return const Center(child: Text("Pas de données météo disponibles"));
    }

    return Column(
      children: hours.map((hour) {
        final data = _weatherData![hour];
        final tempKelvin = data["temperature"]["2m"];
        final tempCelsius = tempKelvin - 273.15;
        final pressurePa = data["pression"]["niveau_de_la_mer"];
        final pressureHpa = pressurePa / 100;
        final speedWindMsec = data["vent_moyen"]["10m"];
        final speedWindKmh = speedWindMsec * 3.6;
        final clouds = data["nebulosite"]["totale"];


        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Heure : $hour"),
                Text("Température : ${tempCelsius.toStringAsFixed(1)} °C"),
                Text("Pression : ${pressureHpa.toStringAsFixed(1)} hPa"),
                Text("Vent moyen : ${speedWindKmh.toStringAsFixed(1)} km/h"),
                Text("Humidité : ${data["humidite"]["2m"]} %"),

                // if (clouds > 0 && clouds < 10)
                // Icon(Icons.sunny)
                // else if (clouds >= 10 && clouds < 30)
                // Icon(Icons.wb_sunny)
                // else if (clouds >= 30 && clouds < 50)
                // Icon(Icons.cloud)
                // else if (clouds >= 50 && clouds < 70)
                // Icon(Icons.cloud_queue)
                // else if (clouds >= 70 && clouds <= 100)
                // Icon(Icons.cloud_off)

                cloudIcon(clouds),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}