
import 'dart:convert';
import 'package:http/http.dart' as http;

class TransactionApiService {
  static const String baseUrl =
      'http://10.0.2.2:8082/api/transactions';

  // GET: Load transactions
  static Future<List<Map<String, dynamic>>> getTransactions() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load transactions');
    }
  }

  // POST: Add transaction
  static Future<void> insertTransaction(
      String memberName,
      double amount,
      String paymentMethod,
      String transactionDate,
      ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'memberName': memberName,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'transactionDate': transactionDate,
      }),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception('Failed to add transaction');
    }
  }

  // PUT: Update transaction
  static Future<void> updateTransaction(
      int id,
      String memberName,
      double amount,
      String paymentMethod,
      String transactionDate,
      ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'memberName': memberName,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'transactionDate': transactionDate,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update transaction');
    }
  }

  // DELETE: Delete transaction
  static Future<void> deleteTransaction(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete transaction');
    }
  }
}

