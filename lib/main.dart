import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:sample_demo/screens/auth_wrapper.dart';
import 'package:sample_demo/providers/cart_provider.dart';
import 'package:sample_demo/providers/cellar_provider.dart'; // NEW
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// Elegant Wine & Spirits Color Palette
const Color kDeepBurgundy = Color(0xFF6B1C3D); // Rich wine burgundy
const Color kChampagneGold = Color(0xFFD4AF37); // Luxurious gold accent
const Color kCharcoal = Color(0xFF2C2C2C); // Deep charcoal for text
const Color kCreamWhite = Color(0xFFFAF8F3); // Warm cream background
const Color kSoftGray = Color(0xFFE8E4DD); // Soft gray for subtle elements
const Color kRoseGold = Color(0xFFB76E79); // Rose gold for secondary accents

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final cartProvider = CartProvider();
  cartProvider.initializeAuthListener();

  // NEW: Initialize CellarProvider
  final cellarProvider = CellarProvider();
  cellarProvider.initializeAuthListener();

  runApp(
    MultiProvider( // Changed from ChangeNotifierProvider.value
      providers: [
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: cellarProvider), // NEW
      ],
      child: const MyApp(),
    ),
  );
  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wine & Spirits Boutique',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kDeepBurgundy,
          brightness: Brightness.light,
          primary: kDeepBurgundy,
          onPrimary: Colors.white,
          secondary: kChampagneGold,
          onSecondary: kCharcoal,
          background: kCreamWhite,
          surface: Colors.white,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: kCreamWhite,

        // Elegant serif font for headings, clean sans-serif for body
        textTheme: GoogleFonts.playfairDisplayTextTheme(
          Theme.of(context).textTheme,
        ).copyWith(
          bodyLarge: GoogleFonts.lato(
            fontSize: 16,
            color: kCharcoal,
            letterSpacing: 0.3,
          ),
          bodyMedium: GoogleFonts.lato(
            fontSize: 14,
            color: kCharcoal,
            letterSpacing: 0.3,
          ),
          labelLarge: GoogleFonts.lato(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),

        // Refined elevated button style
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kDeepBurgundy,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: GoogleFonts.lato(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),

        // Minimal outlined button
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: kDeepBurgundy,
            side: const BorderSide(color: kDeepBurgundy, width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        // Clean input fields
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: kSoftGray),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: kSoftGray),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: kDeepBurgundy, width: 2.0),
          ),
          labelStyle: GoogleFonts.lato(
            color: kCharcoal.withOpacity(0.7),
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),

        // Elegant card design
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shadowColor: kCharcoal.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: kSoftGray.withOpacity(0.3), width: 1),
          ),
          clipBehavior: Clip.antiAlias,
        ),

        // Sophisticated AppBar
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: kCharcoal,
          elevation: 0,
          centerTitle: true,
          shadowColor: kCharcoal.withOpacity(0.05),
          titleTextStyle: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: kCharcoal,
            letterSpacing: 0.5,
          ),
        ),

        // Icon theme
        iconTheme: const IconThemeData(
          color: kCharcoal,
          size: 24,
        ),

        // Divider theme
        dividerTheme: DividerThemeData(
          color: kSoftGray,
          thickness: 1,
          space: 1,
        ),
      ),

      home: const AuthWrapper(),
    );
  }
}