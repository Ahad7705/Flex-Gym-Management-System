
import 'package:flutter/material.dart';
import 'member_api_service.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  List<Map<String, dynamic>> members = [];

  int? selectedId;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadMembers();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // GET: Load members from Java Web Service
  Future<void> loadMembers() async {
    setState(() {
      loading = true;
    });

    try {
      final data = await MemberApiService.getMembers();

      if (!mounted) return;

      setState(() {
        members = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage('Error loading members: $e');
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

  void resetFields() {
    _formKey.currentState?.reset();

    nameController.clear();
    emailController.clear();
    phoneController.clear();

    setState(() {
      selectedId = null;
    });
  }

  // POST: Insert member into Java database
  Future<void> insertMember() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await MemberApiService.insertMember(
        nameController.text.trim(),
        emailController.text.trim(),
        phoneController.text.trim(),
      );

      resetFields();
      await loadMembers();

      showMessage('Member added successfully');
    } catch (e) {
      showMessage('Error adding member: $e');
    }
  }

  void selectMember(Map<String, dynamic> member) {
    setState(() {
      selectedId = (member['id'] as num).toInt();

      nameController.text = member['name'].toString();
      emailController.text = member['email'].toString();
      phoneController.text = member['phone'].toString();
    });
  }

  // PUT: Update member in Java database
  Future<void> updateMember() async {
    if (selectedId == null) {
      showMessage('Please select a member first');
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    try {
      await MemberApiService.updateMember(
        selectedId!,
        nameController.text.trim(),
        emailController.text.trim(),
        phoneController.text.trim(),
      );

      resetFields();
      await loadMembers();

      showMessage('Member updated successfully');
    } catch (e) {
      showMessage('Error updating member: $e');
    }
  }

  // DELETE: Delete member from Java database
  Future<void> deleteMember() async {
    if (selectedId == null) {
      showMessage('Please select a member first');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Member'),
        content: const Text(
          'Are you sure you want to delete this member?',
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

    if (confirm != true) return;

    try {
      await MemberApiService.deleteMember(selectedId!);

      resetFields();
      await loadMembers();

      showMessage('Member deleted successfully');
    } catch (e) {
      showMessage('Error deleting member: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text('Admin Management'),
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
                Icons.admin_panel_settings,
                size: 75,
                color: Colors.blue,
              ),

              const SizedBox(height: 15),

              const Text(
                'Flex Gym Member Management',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              // Member Name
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

              // Email
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(value.trim())) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Phone Number
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      !RegExp(r'^[0-9]{8}$').hasMatch(value.trim())) {
                    return 'Enter an 8-digit phone number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              // Insert
              ElevatedButton.icon(
                onPressed: insertMember,
                icon: const Icon(Icons.add),
                label: const Text('Insert Member'),
              ),

              const SizedBox(height: 10),

              // Update
              ElevatedButton.icon(
                onPressed: updateMember,
                icon: const Icon(Icons.edit),
                label: const Text('Update Member'),
              ),

              const SizedBox(height: 10),

              // Delete
              ElevatedButton.icon(
                onPressed: deleteMember,
                icon: const Icon(Icons.delete),
                label: const Text('Delete Member'),
              ),

              const SizedBox(height: 10),

              // Reset
              OutlinedButton.icon(
                onPressed: resetFields,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),

              const SizedBox(height: 25),

              Text(
                'Members List (${members.length})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              if (loading)
                const Center(
                  child: CircularProgressIndicator(),
                )
              else if (members.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No members added yet',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];

                    return Card(
                      color: selectedId == member['id']
                          ? Colors.blue[50]
                          : Colors.white,

                      child: ListTile(
                        leading: const Icon(
                          Icons.person,
                          color: Colors.blue,
                        ),

                        title: Text(member['name'].toString()),

                        subtitle: Text(
                          '${member['email']}\n${member['phone']}',
                        ),

                        isThreeLine: true,

                        trailing: const Icon(Icons.edit),

                        onTap: () {
                          selectMember(member);
                        },
                      ),
                    );
                  },
                ),

              const SizedBox(height: 25),

              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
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
