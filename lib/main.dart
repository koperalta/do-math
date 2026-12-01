import 'package:flutter/material.dart';

import 'package:do_math/controller/auth_controller.dart';
import 'package:do_math/controller/firebase_connector.dart';
import 'package:do_math/model/auth_service.dart';
import 'view/assets/app_palette.dart';
import 'view/auth_gate.dart';
import 'view/home_view.dart';
import 'view/login_view.dart';
import 'view/signup_view.dart';
import 'view/welcome_view.dart';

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

  // TODO: Instantiate shared controllers here as their views are ready:
  // late final ProfileController _profileController;
  // late final SessionController _sessionController;
  // late final DailyChallengeController _dailyChallengeController;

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
      routes: {
        '/welcome': (context) => const WelcomeView(),
        '/login': (context) => LoginView(authController: _authController),
        '/signup': (context) => SignUpView(authController: _authController),
        '/home': (context) => const HomeView(),
        // TODO: Register future screens here:
        // '/profile': (context) => ProfileView(
        //   authController: _authController,
        //   profileController: _profileController,
        // ),
      },
    );
  }
}