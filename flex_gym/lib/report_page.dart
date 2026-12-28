
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  static const String membersUrl =
      'http://10.0.2.2:8082/api/members';

  static const String membershipsUrl =
      'http://10.0.2.2:8082/api/memberships';

  static const String reportsUrl =
      'http://10.0.2.2:8082/api/reports/summary';

  int totalMembers = 0;
  int totalMemberships = 0;
  int totalTransactions = 0;
  double totalRevenue = 0.0;

  List<Map<String, dynamic>> members = [];
  List<Map<String, dynamic>> memberships = [];

  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      // Get members from Java API
      final memberResponse =
      await http.get(Uri.parse(membersUrl));

      if (memberResponse.statusCode != 200) {
        throw Exception('Failed to load members');
      }

      final List memberData = jsonDecode(memberResponse.body);

      // Get memberships from Java API
      final membershipResponse =
      await http.get(Uri.parse(membershipsUrl));

      if (membershipResponse.statusCode != 200) {
        throw Exception('Failed to load memberships');
      }

      final List membershipData =
      jsonDecode(membershipResponse.body);

      // Get report summary from Java API
      final reportResponse =
      await http.get(Uri.parse(reportsUrl));

      if (reportResponse.statusCode != 200) {
        throw Exception('Failed to load report summary');
      }

      final Map<String, dynamic> reportData =
      jsonDecode(reportResponse.body);

      if (!mounted) return;

      setState(() {
        members = memberData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        memberships = membershipData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        totalMembers = reportData['totalMembers'] ?? 0;
        totalMemberships = reportData['totalMemberships'] ?? 0;
        totalTransactions = reportData['totalTransactions'] ?? 0;

        totalRevenue =
            (reportData['totalRevenue'] as num?)?.toDouble() ?? 0.0;

        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = 'Unable to load reports: $e';
      });
    }
  }

  Widget reportCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              icon,
              size: 40,
              color: Colors.blue,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMembersReport() {
    if (members.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('No member records available'),
        ),
      );
    }

    return Column(
      children: members.map((member) {
        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.person,
              color: Colors.blue,
            ),
            title: Text(
              member['name']?.toString() ?? '',
            ),
            subtitle: Text(
              'Email: ${member['email']}\n'
                  'Phone: ${member['phone']}',
            ),
            isThreeLine: true,
          ),
        );
      }).toList(),
    );
  }

  Widget buildMembershipReport() {
    if (memberships.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('No membership records available'),
        ),
      );
    }

    return Column(
      children: memberships.map((membership) {
        final fee =
            (membership['totalFee'] as num?)?.toDouble() ?? 0.0;

        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.card_membership,
              color: Colors.blue,
            ),
            title: Text(
              membership['memberName']?.toString() ?? '',
            ),
            subtitle: Text(
              'Plan: ${membership['membershipType']}\n'
                  'Duration: ${membership['months']} months\n'
                  'Total Fee: ${fee.toStringAsFixed(3)} OMR',
            ),
            isThreeLine: true,
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Flex Gym Reports'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: loadReports,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Reports',
          ),
        ],
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 50,
              ),
              const SizedBox(height: 15),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: loadReports,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : RefreshIndicator(
        onRefresh: loadReports,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(
              Icons.bar_chart,
              size: 90,
              color: Colors.blue,
            ),
            const SizedBox(height: 15),
            const Text(
              'Gym Reports',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Flex Gym Management Reports',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 30),

            reportCard(
              title: 'Total Members',
              value: totalMembers.toString(),
              icon: Icons.people,
            ),

            reportCard(
              title: 'Total Memberships',
              value: totalMemberships.toString(),
              icon: Icons.card_membership,
            ),

            reportCard(
              title: 'Total Transactions',
              value: totalTransactions.toString(),
              icon: Icons.receipt_long,
            ),

            reportCard(
              title: 'Total Membership Fees',
              value: '${totalRevenue.toStringAsFixed(3)} OMR',
              icon: Icons.attach_money,
            ),

            const SizedBox(height: 25),

            const Text(
              'Members Report',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            buildMembersReport(),

            const SizedBox(height: 25),

            const Text(
              'Membership Report',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            buildMembershipReport(),

            const SizedBox(height: 30),

            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Home'),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
