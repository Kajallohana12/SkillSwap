import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/skill.dart';
import 'auth_service.dart';

class SkillService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<List<Skill>> getSkills() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.apiUrl}/skills'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load skills');
    }

    final List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => Skill.fromJson(json as Map<String, dynamic>)).toList();
  }

  static Future<Skill> getSkill(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.apiUrl}/skills/$id'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Skill not found');
    }
    return Skill.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  static Future<List<Skill>> getMySkills() async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('${ApiConfig.apiUrl}/skills/mine'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load your skills');
    }

    final List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => Skill.fromJson(json as Map<String, dynamic>)).toList();
  }

  static Future<Skill> createSkill({
    required String name,
    required String description,
    required String experience,
    required String exchange,
  }) async {
    final headers = await _authHeaders();
    final response = await http.post(
      Uri.parse('${ApiConfig.apiUrl}/skills'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'description': description,
        'experience': experience,
        'exchange': exchange,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 201) {
      throw Exception(data['error'] ?? 'Failed to create skill');
    }
    return Skill.fromJson(data);
  }

  static Future<Skill> updateSkill({
    required int id,
    required String name,
    required String description,
    required String experience,
    required String exchange,
  }) async {
    final headers = await _authHeaders();
    final response = await http.put(
      Uri.parse('${ApiConfig.apiUrl}/skills/$id'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'description': description,
        'experience': experience,
        'exchange': exchange,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(data['error'] ?? 'Failed to update skill');
    }
    return Skill.fromJson(data);
  }

  static Future<void> deleteSkill(int id) async {
    final headers = await _authHeaders();
    final response = await http.delete(
      Uri.parse('${ApiConfig.apiUrl}/skills/$id'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(data['error'] ?? 'Failed to delete skill');
    }
  }
}
