import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_core/firebase_core.dart'; // Firebase
import 'services/api_service.dart';
import 'services/notification_service.dart'; // Import Notif
import 'screens/boot_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  await Firebase.initializeApp(); // Init Firebase
  await NotificationService.init(); // Init Notif
  runApp(const DevCoreApp());
}

class DevCoreApp extends StatelessWidget {
  const DevCoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevCORE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF020617),
        primaryColor: const Color(0xFF1d4ed8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0f172a),
          elevation: 0,
          centerTitle: true
        ),
        textTheme: GoogleFonts.robotoTextTheme(ThemeData.dark().textTheme),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF1d4ed8),
          secondary: Color(0xFF3b82f6),
          error: Color(0xFFef4444),
        ),
      ),
      home: const BootScreen(),
    );
  }
}
