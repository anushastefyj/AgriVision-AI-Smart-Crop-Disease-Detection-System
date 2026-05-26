import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'utils/constants.dart';
// Note: You must generate firebase_options.dart using FlutterFire CLI
// import 'firebase_options.dart'; 

import 'providers/language_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/diagnosis_provider.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Try to initialize Firebase. If firebase_options.dart is missing,
  // we catch the error so the app still builds to show the UI.
  try {
    // await Firebase.initializeApp(
    //   options: DefaultFirebaseOptions.currentPlatform,
    // );
    // NOTE: Commented out to prevent crash if FIREBASE_SETUP.md isn't followed yet.
    // Uncomment once Firebase is configured via CLI.
  } catch (e) {
    print('Firebase initialization failed (did you run flutterfire configure?): $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DiagnosisProvider()),
      ],
      child: const CropDoctorApp(),
    ),
  );
}

class CropDoctorApp extends StatelessWidget {
  const CropDoctorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crop Disease Doctor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppConstants.primaryGreen),
        // Noto Sans Telugu supports both English and Telugu characters
        textTheme: GoogleFonts.notoSansTeluguTextTheme(Theme.of(context).textTheme),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Load history once when app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<DiagnosisProvider>().loadHistory(auth.user?.uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthProvider>().state;

    // Show loading while initializing Firebase auth state
    if (authState == AuthState.initial || authState == AuthState.loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppConstants.primaryGreen),
        ),
      );
    }

    // If authenticated (even anonymously), show Home. Else, Login.
    if (authState == AuthState.authenticated) {
      return const HomeScreen();
    } else {
      return const LoginScreen();
    }
  }
}
