import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart'; // Import Notif & Audio

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});
  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  late ConfettiController _confettiController;
  bool loading = false;
  bool claimedToday = false;
  int userCoins = 0;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _initData();
  }

  void _initData() {
    userCoins = ApiService.user?['coins'] ?? 0;
    final user = ApiService.user;
    if (user != null && user['lastDailyClaim'] != null) {
      final last = DateTime.parse(user['lastDailyClaim']).toLocal();
      final now = DateTime.now();
      if (last.day == now.day && last.month == now.month && last.year == now.year) {
        setState(() => claimedToday = true);
      }
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _claim() async {
    setState(() => loading = true);
    try {
      // 1. Klaim ke API
      final res = await ApiService.post('/game/daily', {});
      
      // 2. Play Sound (Berhasil)
      await NotificationService.playSuccessSound();

      // 3. Schedule Notif Besok
      await NotificationService.scheduleDailyReminder();

      // 4. Update UI
      await ApiService.refreshProfile(); 
      setState(() {
        claimedToday = true;
        userCoins = ApiService.user?['coins'] ?? 0;
      });
      _confettiController.play();

      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text(res['message'])));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text("Failed to claim")));
    } finally {
      if(mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2e1065), Color(0xFF1d4ed8), Color(0xFF020617)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(FontAwesomeIcons.coins, color: Colors.amber, size: 40),
                  const SizedBox(height: 10),
                  RetroText("MY COINS: $userCoins", size: 14, color: Colors.amberAccent),
                  const SizedBox(height: 40),

                  // CARD REWARD
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.amber.withOpacity(0.2),
                                boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.5), blurRadius: 30)]
                              ),
                              child: const Icon(FontAwesomeIcons.gift, size: 50, color: Colors.white),
                            ).animate(onPlay: (c)=>c.repeat(reverse:true)).scaleXY(end: 1.1, duration: 1.seconds),
                            
                            const SizedBox(height: 20),
                            Text("Hadiah Hari Ini", style: GoogleFonts.rubik(color: Colors.white, fontSize: 16)),
                            Text("50 COINS", style: GoogleFonts.pressStart2p(color: Colors.amber, fontSize: 20, height: 2)),
                            
                            const SizedBox(height: 30),
                            
                            if (!claimedToday)
                              ElevatedButton(
                                onPressed: loading ? null : _claim,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10b981),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                ),
                                child: Text(loading ? "Mengklaim..." : "Klaim Sekarang!", 
                                  style: GoogleFonts.rubik(fontWeight: FontWeight.bold, fontSize: 16)
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.green)
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle, color: Colors.green),
                                    SizedBox(width: 10),
                                    Text("Sudah Diklaim", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))
                                  ],
                                ),
                              ).animate().fadeIn().scale()
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
            ),
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.amber, Colors.yellow, Colors.white],
            ),
          ),
        ],
      ),
    );
  }
}
