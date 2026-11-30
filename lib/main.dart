
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'services/auth_service.dart';

import 'screens/login_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/customer_main_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: const FinaamisuApp(),
    ),
  );
}

class FinaamisuApp extends StatelessWidget {
  const FinaamisuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Finaamisu',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD98291),
        ),
        useMaterial3: true,
      ),
      home: const AuthCheckScreen(),
    );
  }
}

class AuthCheckScreen extends StatelessWidget {
  const AuthCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: AuthService.getUserRole(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFFFF8F0),
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFD98291),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Gagal memeriksa sesi login.'),
            ),
          );
        }

        final role = snapshot.data;

        if (role == 'admin') {
          return const AdminDashboardScreen();
        }

        if (role == 'customer') {
          return const CustomerMainScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
