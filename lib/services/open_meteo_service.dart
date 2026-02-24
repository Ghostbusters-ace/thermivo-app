import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenMeteoService {
  static Future<double> fetchTemperature({
    required double latitude,
    required double longitude,
    double offset = 0,
  }) async {
    final url =
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$latitude'
        '&longitude=$longitude'
        '&current=temperature_2m';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Erreur Open-Meteo');
    }

    final data = jsonDecode(response.body);
    final temp = data['current']['temperature_2m'];

    return (temp + offset).toDouble();
  }
}
