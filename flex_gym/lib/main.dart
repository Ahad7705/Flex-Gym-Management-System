
import 'package:flutter/material.dart';

import 'login_page.dart';
import 'register_page.dart';
import 'home_page.dart';
import 'admin_page.dart';
import 'membership_page.dart';
import 'calculate_page.dart';
import 'report_page.dart';
import 'transaction_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlexGymApp());
}

class FlexGymApp extends StatelessWidget {
  const FlexGymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flex Gym Management System',

      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              vertical: 15,
              horizontal: 20,
            ),
          ),
        ),
      ),

      initialRoute: '/login',

      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/admin': (context) => const AdminPage(),
        '/membership': (context) => const MembershipPage(),
        '/calculate': (context) => const CalculatePage(),
        '/reports': (context) => const ReportPage(),
        '/transactions': (context) => const TransactionPage(),
      },
    );
  }
}
