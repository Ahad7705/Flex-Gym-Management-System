
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> closeApp(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Close Application'),
          content: const Text(
            'Are you sure you want to close Flex Gym?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Exit'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      SystemNavigator.pop();
    }
  }

  Widget menuButton(
      BuildContext context,
      String title,
      IconData icon,
      String route,
      ) {
    return SizedBox(
      height: 65,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushNamed(context, route);
        },
        icon: Icon(icon, size: 28),
        label: Text(
          title,
          style: const TextStyle(fontSize: 17),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Flex Gym'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginPage(),
                ),
                    (route) => false,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.fitness_center,
              size: 90,
              color: Colors.blue,
            ),

            const SizedBox(height: 15),

            const Text(
              'Welcome to Flex Gym',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Gym Membership Management System',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 35),

            menuButton(
              context,
              'Admin Management',
              Icons.admin_panel_settings,
              '/admin',
            ),

            const SizedBox(height: 15),

            menuButton(
              context,
              'Membership Management',
              Icons.people,
              '/membership',
            ),

            const SizedBox(height: 15),

            menuButton(
              context,
              'Transaction Management',
              Icons.payment,
              '/transactions',
            ),

            const SizedBox(height: 15),

            menuButton(
              context,
              'Calculate Membership Fees',
              Icons.calculate,
              '/calculate',
            ),

            const SizedBox(height: 15),

            menuButton(
              context,
              'View Reports',
              Icons.bar_chart,
              '/reports',
            ),

            const SizedBox(height: 25),

            OutlinedButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginPage(),
                  ),
                      (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: () {
                closeApp(context);
              },
              icon: const Icon(Icons.exit_to_app),
              label: const Text('Close App'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
