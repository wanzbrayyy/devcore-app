import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../widgets/retro_widgets.dart';
import 'terminal_screen.dart';
import 'profile_screen.dart';
import 'leaderboard_screen.dart';
import 'reward_screen.dart';
import 'admin_screen.dart';
import 'demon_screen.dart';
import 'settings_screen.dart';
import 'global_chat_screen.dart';
import 'docs_screen.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  Map<String, dynamic>? user;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // Dipanggil saat kembali dari halaman lain (misal dari profile setelah ganti foto)
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshData();
  }

  Future<void> _refreshData() async {
    await ApiService.refreshProfile();
    if (mounted) {
      setState(() {
        user = ApiService.user;
        loading = false;
      });
    }
  }

  void _navTo(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _refreshData(); // Refresh saat kembali ke home
  }

  void _logout() async {
    await ApiService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF020617),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF1d4ed8))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER PROFILE (REALTIME UPDATE)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RetroText("WELCOME OPERATOR,", size: 10, color: Colors.grey),
                      const SizedBox(height: 5),
                      RetroText(user?['username'] ?? "USER", size: 16, color: Colors.white, isBold: true),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _navTo(const ProfileScreen()),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF1d4ed8), width: 2),
                        boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.5), blurRadius: 10)]
                      ),
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.black,
                        backgroundImage: NetworkImage(
                          // Tambahkan timestamp agar gambar tidak dicache (force refresh)
                          "${user?['avatarUrl']?.toString().replaceAll('.svg', '.png')}?t=${DateTime.now().millisecondsSinceEpoch}"
                        ),
                      ),
                    ),
                  )
                ],
              ),

              const SizedBox(height: 30),

              // HERO SECTION
              GestureDetector(
                onTap: () => _navTo(const TerminalScreen()),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1d4ed8), Color(0xFF1e3a8a)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blueAccent),
                    boxShadow: [
                      BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))
                    ]
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(10)
                        ),
                        child: const Icon(FontAwesomeIcons.terminal, size: 30, color: Colors.white),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const RetroText("LAUNCH TERMINAL", size: 12, isBold: true),
                          const SizedBox(height: 5),
                          Text("Execute AI Commands", style: GoogleFonts.roboto(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16)
                    ],
                  ),
                ),
              ).animate().scale(delay: 100.ms, duration: 400.ms, curve: Curves.easeOutBack),

              const SizedBox(height: 30),
              const RetroText("SYSTEM MODULES", size: 10, color: Colors.grey),
              const SizedBox(height: 15),

              // GRID MENU
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.4,
                children: [
                  _buildMenuCard("DAILY DROP", FontAwesomeIcons.gift, Colors.greenAccent, () => _navTo(const RewardScreen())),
                  _buildMenuCard("LEADERBOARD", FontAwesomeIcons.trophy, Colors.amber, () => _navTo(const LeaderboardScreen())),
                  _buildMenuCard("GLOBAL IRC", FontAwesomeIcons.globe, Colors.cyan, () => _navTo(const GlobalChatScreen())),
                  _buildMenuCard("DOCUMENTATION", FontAwesomeIcons.book, Colors.purpleAccent, () => _navTo(const DocsScreen())),
                  
                  if (ApiService.isAdmin)
                    _buildMenuCard("ADMIN PANEL", FontAwesomeIcons.shieldHalved, Colors.orange, () => _navTo(const AdminScreen())),
                  
                  if (ApiService.isDemon)
                    _buildMenuCard("DEMON TOOLS", FontAwesomeIcons.skull, Colors.redAccent, () => _navTo(const DemonScreen()), isDanger: true),

                  _buildMenuCard("SETTINGS", FontAwesomeIcons.gear, Colors.grey, () => _navTo(const SettingsScreen())),
                  _buildMenuCard("LOGOUT", FontAwesomeIcons.rightFromBracket, Colors.red, _logout),
                ],
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(String title, IconData icon, Color color, VoidCallback onTap, {bool isDanger = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: color.withOpacity(0.2),
        highlightColor: color.withOpacity(0.1),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0f172a),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDanger ? Colors.red.withOpacity(0.5) : const Color(0xFF1e293b)),
            boxShadow: [
              BoxShadow(
                color: isDanger ? Colors.red.withOpacity(0.1) : Colors.black26, 
                blurRadius: 5, 
                offset: const Offset(0, 4)
              )
            ]
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: color),
              const SizedBox(height: 12),
              RetroText(title, size: 8, color: Colors.white70, align: TextAlign.center),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.2, curve: Curves.easeOut);
  }
}
