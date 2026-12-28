
import 'dart:convert';
import 'package:http/http.dart' as http;

class CalculateApiService {
  static const String baseUrl =
      'http://10.0.2.2:8082/api/calculate/fee';

  static Future<double> calculateFee(
      String membershipType,
      int months,
      ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'membershipType': membershipType,
        'months': months,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['totalFee'] as num).toDouble();
    } else {
      throw Exception('Failed to calculate membership fee');
    }
  }
}

