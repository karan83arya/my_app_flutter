import 'package:flutter/material.dart';

import 'package:my_app/src/features/auth/login_screen.dart';
import 'package:my_app/src/features/dashboard/dashboard_page.dart';
import 'package:my_app/src/core/storage/secure_storage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> checkLogin() async {

    final token =
        await SecureStorage.getToken();

    return token != null;
  }

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'Login App',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
      ),

      home: FutureBuilder<bool>(

        future: checkLogin(),

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Scaffold(
              body: Center(
                child:
                    CircularProgressIndicator(),
              ),
            );
          }

          if (snapshot.data == true) {

            return const DashboardPage();
          }

          return const LoginScreen();
        },
      ),

      routes: {

        '/dashboard': (context) =>
            const DashboardPage(),
      },
    );
  }
}
