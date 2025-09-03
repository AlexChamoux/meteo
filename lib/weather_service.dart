import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static Future<Map<String, dynamic>> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final url = Uri.parse(
      'http://www.infoclimat.fr/public-api/gfs/json?_ll=$latitude,$longitude&_auth=AxlSRQZ4VnQFKAcwB3EHLgVtAzYKfFN0CnYEZwxpUy4HbANiD29SNANtUC1VegI0VHkHZAA7UmIAa1AoWykDYgNpUj4GbVYxBWoHYgcoBywFKwNiCipTdAprBH0MZlMuB2UDYw9kUi4Da1AxVXoCKVRmB2AAOlJsAGtQN1s2A2kDYVI%2FBnpWKwVsB20HZQc1BWcDZAo8U2wKagQ2DGhTNQdlA24PclI4A2pQMFVjAj5UbgdmADtSdQB8UE5bRQN9AyBSdAYwVnIFdwcwB2kHZw%3D%3D&_c=065e4f3c457c83bbec8740383c98fe55',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur API: ${response.statusCode}');
    }
  }
}
