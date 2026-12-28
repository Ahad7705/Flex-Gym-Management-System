
import 'dart:convert';
import 'package:http/http.dart' as http;

class MemberApiService {
  static const String baseUrl = 'http://10.0.2.2:8082/api/members';

  // GET: View all members
  static Future<List<Map<String, dynamic>>> getMembers() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load members');
    }
  }

  // POST: Add member
  static Future<void> insertMember(
      String name,
      String email,
      String phone,
      ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add member');
    }
  }

  // PUT: Update member
  static Future<void> updateMember(
      int id,
      String name,
      String email,
      String phone,
      ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update member');
    }
  }

  // DELETE: Delete member
  static Future<void> deleteMember(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete member');
    }
  }
}

