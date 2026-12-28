
import 'package:flutter/material.dart';
import 'membership_api_service.dart';

class MembershipPage extends StatefulWidget {
  const MembershipPage({super.key});

  @override
  State<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends State<MembershipPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final monthsController = TextEditingController();

  final Map<String, double> plans = {
    'Basic': 15.0,
    'Standard': 25.0,
    'Premium': 35.0,
  };

  String selectedPlan = 'Basic';
  int? selectedId;
  double totalFee = 0;

  List<Map<String, dynamic>> memberships = [];

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    loadMemberships();
  }

  @override
  void dispose() {
    nameController.dispose();
    monthsController.dispose();
    super.dispose();
  }

  Future<void> loadMemberships() async {
    try {
      final data = await MembershipApiService.getMemberships();

      if (!mounted) return;

      setState(() {
        memberships = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);
      showMessage('Error loading memberships: $e');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void calculateFee() {
    if (!_formKey.currentState!.validate()) return;

    final months = int.parse(monthsController.text.trim());
    final monthlyFee = plans[selectedPlan]!;

    setState(() {
      totalFee = monthlyFee * months;
    });
  }

  void resetFields() {
    _formKey.currentState?.reset();

    nameController.clear();
    monthsController.clear();

    setState(() {
      selectedPlan = 'Basic';
      selectedId = null;
      totalFee = 0;
    });
  }

  Future<void> insertMembership() async {
    if (saving || !_formKey.currentState!.validate()) return;

    final months = int.parse(monthsController.text.trim());
    final monthlyFee = plans[selectedPlan]!;
    final total = monthlyFee * months;

    setState(() => saving = true);

    try {
      await MembershipApiService.insertMembership(
        nameController.text.trim(),
        selectedPlan,
        months,
        monthlyFee,
        total,
      );

      if (!mounted) return;

      resetFields();
      await loadMemberships();

      showMessage('Membership added successfully');
    } catch (e) {
      showMessage('Error adding membership: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  void selectMembership(Map<String, dynamic> membership) {
    final plan = membership['membershipType'].toString();

    setState(() {
      selectedId = (membership['id'] as num).toInt();

      nameController.text =
          membership['memberName'].toString();

      selectedPlan = plans.containsKey(plan) ? plan : 'Basic';

      monthsController.text =
          membership['months'].toString();

      totalFee =
          (membership['totalFee'] as num).toDouble();
    });
  }

  Future<void> updateMembership() async {
    if (saving) return;

    if (selectedId == null) {
      showMessage('Please select a membership first');
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final months = int.parse(monthsController.text.trim());
    final monthlyFee = plans[selectedPlan]!;
    final total = monthlyFee * months;

    setState(() => saving = true);

    try {
      await MembershipApiService.updateMembership(
        selectedId!,
        nameController.text.trim(),
        selectedPlan,
        months,
        monthlyFee,
        total,
      );

      if (!mounted) return;

      resetFields();
      await loadMemberships();

      showMessage('Membership updated successfully');
    } catch (e) {
      showMessage('Error updating membership: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> deleteMembership() async {
    if (saving) return;

    if (selectedId == null) {
      showMessage('Please select a membership first');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Membership'),
        content: const Text(
          'Are you sure you want to delete this membership?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => saving = true);

    try {
      await MembershipApiService.deleteMembership(selectedId!);

      if (!mounted) return;

      resetFields();
      await loadMemberships();

      showMessage('Membership deleted successfully');
    } catch (e) {
      showMessage('Error deleting membership: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Membership Management'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.card_membership,
                size: 75,
                color: Colors.blue,
              ),
              const SizedBox(height: 15),
              const Text(
                'Flex Gym Membership Management',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),

              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Member Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter member name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: selectedPlan,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Membership Type',
                  border: OutlineInputBorder(),
                ),
                items: plans.entries.map((entry) {
                  return DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(
                      '${entry.key} - '
                          '${entry.value.toStringAsFixed(3)} OMR/month',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: saving
                    ? null
                    : (value) {
                  if (value != null) {
                    setState(() {
                      selectedPlan = value;
                      totalFee = 0;
                    });
                  }
                },
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: monthsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of Months',
                  prefixIcon: Icon(Icons.calendar_month),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final months = int.tryParse(value?.trim() ?? '');

                  if (months == null || months <= 0 || months > 120) {
                    return 'Enter a number from 1 to 120';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: saving ? null : calculateFee,
                icon: const Icon(Icons.calculate),
                label: const Text('Calculate'),
              ),
              const SizedBox(height: 10),

              Text(
                'Total Fee: ${totalFee.toStringAsFixed(3)} OMR',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: saving ? null : insertMembership,
                icon: const Icon(Icons.add),
                label: const Text('Insert Membership'),
              ),
              const SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: saving ? null : updateMembership,
                icon: const Icon(Icons.edit),
                label: const Text('Update Membership'),
              ),
              const SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: saving ? null : deleteMembership,
                icon: const Icon(Icons.delete),
                label: const Text('Delete Membership'),
              ),
              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: saving ? null : resetFields,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
              const SizedBox(height: 25),

              Text(
                'Membership Records (${memberships.length})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              if (loading)
                const Center(child: CircularProgressIndicator())
              else if (memberships.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No membership records available',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: memberships.length,
                  itemBuilder: (context, index) {
                    final membership = memberships[index];

                    return Card(
                      color: selectedId == membership['id']
                          ? Colors.blue[50]
                          : Colors.white,
                      child: ListTile(
                        leading: const Icon(
                          Icons.card_membership,
                          color: Colors.blue,
                        ),
                        title: Text(
                          membership['memberName'].toString(),
                        ),
                        subtitle: Text(
                          '${membership['membershipType']} | '
                              '${membership['months']} months\n'
                              '${(membership['totalFee'] as num).toStringAsFixed(3)} OMR',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.edit),
                        onTap: () => selectMembership(membership),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 25),

              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
