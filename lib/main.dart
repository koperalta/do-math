import 'package:flutter/material.dart';

import 'package:do_math/controller/auth_controller.dart';
import 'package:do_math/controller/firebase_connector.dart';
import 'package:do_math/model/auth_service.dart';
import 'package:do_math/view/assets/app_palette.dart';
import 'package:do_math/view/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConnector.initialize();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(
      AuthService(FirebaseConnector.auth, FirebaseConnector.db),
    );
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'doMath',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppPalette.white1,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppPalette.blue3,
          primary: AppPalette.blue3,
          secondary: AppPalette.accent,
        ),
        useMaterial3: true,
      ),
      home: AuthGate(authController: _authController),
    );
  }
}