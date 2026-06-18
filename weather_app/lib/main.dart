import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'weather_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  Map<String, dynamic>? weatherData;
  bool isLoading = true;

  final TextEditingController cityController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    getCurrentWeather();
  }

  Future<void> getCurrentWeather() async {
    LocationPermission permission =
        await Geolocator.requestPermission();

    Position position =
        await Geolocator.getCurrentPosition();

    WeatherService service = WeatherService();

    final data = await service.getWeather(
      position.latitude,
      position.longitude,
    );

    setState(() {
      weatherData = data;
      isLoading = false;
    });
  }

  Future<void> searchCity() async {
    if (cityController.text.isEmpty) return;

    setState(() {
      isLoading = true;
    });

    WeatherService service = WeatherService();

    final data = await service.getWeatherByCity(
      cityController.text,
    );

    setState(() {
      weatherData = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather App"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: cityController,
              decoration: InputDecoration(
                labelText: "Cari Kota",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: searchCity,
                ),
                border: const OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Center(
                child: isLoading
                    ? const CircularProgressIndicator()
                    : Card(
                        elevation: 5,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud,
                                size: 80,
                                color: Colors.blue,
                              ),
                              const SizedBox(height: 15),
                              Text(
                                "${weatherData!['current']['temperature_2m']} °C",
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Humidity: ${weatherData!['current']['relative_humidity_2m']}%",
                                style: const TextStyle(
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}