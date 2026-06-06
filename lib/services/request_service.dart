import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/request.dart';
import 'auth_service.dart';

class RequestService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<List<SkillRequest>> getMyRequests() async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('${ApiConfig.apiUrl}/requests'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load requests');
    }

    final List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => SkillRequest.fromJson(json as Map<String, dynamic>)).toList();
  }

  static Future<SkillRequest> createRequest({
    required String offeredSkill,
    required String requestedSkill,
    int? toUserId,
  }) async {
    final headers = await _authHeaders();
    final response = await http.post(
      Uri.parse('${ApiConfig.apiUrl}/requests'),
      headers: headers,
      body: jsonEncode({
        'offeredSkill': offeredSkill,
        'requestedSkill': requestedSkill,
        'toUserId': toUserId,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 201) {
      throw Exception(data['error'] ?? 'Failed to create request');
    }
    return SkillRequest.fromJson(data);
  }

  static Future<SkillRequest> updateStatus(int id, String status) async {
    final headers = await _authHeaders();
    final response = await http.put(
      Uri.parse('${ApiConfig.apiUrl}/requests/$id'),
      headers: headers,
      body: jsonEncode({'status': status}),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(data['error'] ?? 'Failed to update request');
    }
    return SkillRequest.fromJson(data);
  }

  static Future<void> deleteRequest(int id) async {
    final headers = await _authHeaders();
    final response = await http.delete(
      Uri.parse('${ApiConfig.apiUrl}/requests/$id'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(data['error'] ?? 'Failed to delete request');
    }
  }
}
