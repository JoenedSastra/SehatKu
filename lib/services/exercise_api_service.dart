import 'dart:convert';
import 'package:http/http.dart' as http;

class ExerciseApiService {
  static const String _baseUrl = 'https://wger.de/api/v2/exerciseinfo/';
  Future<List<Map<String, dynamic>>> getExercises({int limit = 10}) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {'limit': '$limit', 'language': '2'});
    final response = await http.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('REST API gagal (HTTP ${response.statusCode})');
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return (decoded['results'] as List<dynamic>).cast<Map<String, dynamic>>();
  }
}
