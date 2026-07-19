import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/liveness_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AuraApp());
}

class AuraApp extends StatelessWidget {
  const AuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aura AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0614),
        primaryColor: const Color(0xFFFF2A54),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF2A54),
          secondary: Color(0xFF8E2DE2),
          surface: Color(0xFF1B0B2E),
          background: Color(0xFF0D0614),
        ),
        textTheme: GoogleFonts.outfitTextTheme(
          ThemeData.dark().textTheme,
        ),
        useMaterial3: true,
      ),
      home: const LivenessScreen(),
    );
  }
}
