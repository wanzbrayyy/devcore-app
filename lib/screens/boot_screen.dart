import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'auth_screen.dart';
import 'home_screen.dart'; // PERBAIKAN: Import HomeScreen

class BootScreen extends StatefulWidget {
  const BootScreen({super.key});
  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> {
  List<String> logs = [];
  final List<String> bootText = [
    "Initializing Kernel...", "Mounting VFS...", "Checking Integrity...",
    "Loading Neural Network...", "Establishing Connection...", "System Ready."
  ];

  @override
  void initState() {
    super.initState();
    _runBoot();
  }

  void _runBoot() async {
    for (var line in bootText) {
      await Future.delayed(const Duration(milliseconds: 300));
      if(mounted) setState(() => logs.add("[ OK ] $line"));
    }
    
    // Inisialisasi Service (Cek Token)
    await ApiService.init();
    
    if(mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(
        // PERBAIKAN: Arahkan ke HomeScreen (Dashboard) bukan MainShell
        builder: (_) => ApiService.isAuthenticated ? const HomeScreen() : const AuthScreen()
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 50),
            Text("DevCORE OS v2.3", style: GoogleFonts.pressStart2p(color: Colors.blue, fontSize: 16)),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: logs.length,
                itemBuilder: (ctx, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(logs[i], style: GoogleFonts.firaCode(color: Colors.greenAccent, fontSize: 12)),
                ),
              ),
            ),
            const LinearProgressIndicator(color: Colors.blue, backgroundColor: Colors.grey)
          ],
        ),
      ),
    );
  }
}
