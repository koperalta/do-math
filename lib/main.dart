import 'package:do_math/view/profile_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'view/welcome_view.dart';
import 'view/login_view.dart';
import 'view/signup_view.dart';
import 'view/assets/app_palette.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      home: const WelcomeView(),
      initialRoute: '/welcome',
      routes: {
        '/welcome': (context) => const WelcomeView(),
        '/login': (context) => const LoginView(),
        '/profile':(context) => const ProfileView(userID: 'Un4XZRjzKUXZlChkqsIkLSiP5mq1'),
        '/signup': (context) => const SignUpView(),
      },
    );
  }
}
