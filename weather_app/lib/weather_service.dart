import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  Future<Map<String, dynamic>> getWeather(
      double latitude,
      double longitude) async {
    final url =
        'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current=temperature_2m,relative_humidity_2m,weather_code';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal mengambil data cuaca');
    }
  }

  Future<Map<String, dynamic>> getWeatherByCity(
      String city) async {
    final geoUrl =
        'https://geocoding-api.open-meteo.com/v1/search?name=$city&count=1';

    final geoResponse = await http.get(Uri.parse(geoUrl));

    if (geoResponse.statusCode == 200) {
      final geoData = jsonDecode(geoResponse.body);

      double lat = geoData['results'][0]['latitude'];
      double lon = geoData['results'][0]['longitude'];

      return getWeather(lat, lon);
    } else {
      throw Exception('Kota tidak ditemukan');
    }
  }
}