
import 'dart:convert';
import 'package:http/http.dart' as http;

class MembershipApiService {
  static const String baseUrl =
      'http://10.0.2.2:8082/api/memberships';

  // GET: View all memberships
  static Future<List<Map<String, dynamic>>> getMemberships() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load memberships');
    }
  }

  // POST: Add membership
  static Future<void> insertMembership(
      String memberName,
      String membershipType,
      int months,
      double monthlyFee,
      double totalFee,
      ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'memberName': memberName,
        'membershipType': membershipType,
        'months': months,
        'monthlyFee': monthlyFee,
        'totalFee': totalFee,
      }),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception('Failed to add membership');
    }
  }

  // PUT: Update membership
  static Future<void> updateMembership(
      int id,
      String memberName,
      String membershipType,
      int months,
      double monthlyFee,
      double totalFee,
      ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'memberName': memberName,
        'membershipType': membershipType,
        'months': months,
        'monthlyFee': monthlyFee,
        'totalFee': totalFee,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update membership');
    }
  }

  // DELETE: Delete membership
  static Future<void> deleteMembership(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete membership');
    }
  }
}

