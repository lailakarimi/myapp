import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String baseUrl;
  final String apiKey;

  WeatherService({required this.baseUrl, required this.apiKey});

  Future<dynamic> getWeatherData(String city) async {
    final url = '$baseUrl?q=$city&units=imperial&cnt=8&appid=$apiKey';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load weather data: '+ response.body);
    }
  }
}
