
import 'package:flutter/material.dart';
import 'calculate_api_service.dart';

class CalculatePage extends StatefulWidget {
  const CalculatePage({super.key});

  @override
  State<CalculatePage> createState() => _CalculatePageState();
}

class _CalculatePageState extends State<CalculatePage> {
  final _formKey = GlobalKey<FormState>();

  final monthsController = TextEditingController();

  String selectedMembership = 'Basic';
  double totalFee = 0;
  bool calculated = false;
  bool loading = false;

  final Map<String, double> membershipPrices = {
    'Basic': 15,
    'Standard': 25,
    'Premium': 35,
  };

  @override
  void dispose() {
    monthsController.dispose();
    super.dispose();
  }

  Future<void> calculateFee() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      loading = true;
      calculated = false;
      totalFee = 0;
    });

    try {
      final int months = int.parse(monthsController.text.trim());

      final result = await CalculateApiService.calculateFee(
        selectedMembership,
        months,
      );

      if (!mounted) return;

      setState(() {
        totalFee = result;
        calculated = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to calculate. Check Java connection.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  void resetFields() {
    monthsController.clear();

    _formKey.currentState?.reset();

    setState(() {
      selectedMembership = 'Basic';
      totalFee = 0;
      calculated = false;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Calculate Membership Fees'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 25),

              const Icon(
                Icons.calculate,
                size: 90,
                color: Colors.blue,
              ),

              const SizedBox(height: 20),

              const Text(
                'Membership Fee Calculator',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Calculate your Flex Gym membership cost',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 35),

              DropdownButtonFormField<String>(
                value: selectedMembership,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Membership Type',
                  prefixIcon: Icon(Icons.card_membership),
                  border: OutlineInputBorder(),
                ),
                items: membershipPrices.keys.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(
                      '$type - ${membershipPrices[type]!.toStringAsFixed(3)} OMR',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: loading
                    ? null
                    : (value) {
                  if (value != null) {
                    setState(() {
                      selectedMembership = value;
                      totalFee = 0;
                      calculated = false;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: monthsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of Months',
                  prefixIcon: Icon(Icons.calendar_month),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    totalFee = 0;
                    calculated = false;
                  });
                },
                validator: (value) {
                  final months = int.tryParse(value?.trim() ?? '');

                  if (months == null || months < 1 || months > 120) {
                    return 'Enter months between 1 and 120';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: loading ? null : calculateFee,
                  icon: loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.calculate),
                  label: Text(
                    loading ? 'Calculating...' : 'Calculate',
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: loading ? null : resetFields,
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'Reset',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.blue,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Total Membership Fee',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      calculated
                          ? '${totalFee.toStringAsFixed(3)} OMR'
                          : '0.000 OMR',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Membership Prices (Per Month)',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              const Card(
                child: ListTile(
                  leading: Icon(Icons.fitness_center),
                  title: Text('Basic Membership'),
                  trailing: Text('15 OMR'),
                ),
              ),

              const Card(
                child: ListTile(
                  leading: Icon(Icons.star_half),
                  title: Text('Standard Membership'),
                  trailing: Text('25 OMR'),
                ),
              ),

              const Card(
                child: ListTile(
                  leading: Icon(Icons.star),
                  title: Text('Premium Membership'),
                  trailing: Text('35 OMR'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
