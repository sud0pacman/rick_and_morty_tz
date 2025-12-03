import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rick_and_morty/models/character_model.dart';

class ApiService {
  static const String baseUrl = 'https://rickandmortyapi.com/api';
  
  static Future<List<Character>> fetchCharacters(int page) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/character?page=$page'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;
        return results.map((json) => Character.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}