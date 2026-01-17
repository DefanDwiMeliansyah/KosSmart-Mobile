import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/controller/auth_controller.dart';
import 'features/auth/pages/login_page.dart';
import 'features/pages/home_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController(),
      child: Consumer<AuthController>(
        builder: (context, auth, _) {
          if (auth.loading) {
            return const MaterialApp(
              home: Scaffold(body: Center(child: CircularProgressIndicator())),
            );
          }

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: auth.isLoggedIn ? HomePage() : LoginPage(),
          );
        },
      ),
    );
  }
}
