import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../widgets/retro_widgets.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiService.get('/game/leaderboard');
      if (mounted) {
        setState(() {
          users = (res is List) ? res : [];
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const RetroText("HALL OF FAME", color: Colors.amber), backgroundColor: const Color(0xFF0f172a)),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.amber))
        : users.isEmpty 
            ? Center(child: Text("No Data Available", style: GoogleFonts.firaCode(color: Colors.grey)))
            : ListView.separated(
                padding: const EdgeInsets.all(15),
                itemCount: users.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (ctx, i) {
                  final u = users[i];
                  return Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0f172a),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: i < 3 ? Colors.amber : Colors.grey.shade800),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 40,
                          child: Text("#${i + 1}", style: GoogleFonts.pressStart2p(
                            fontSize: 14, 
                            color: i == 0 ? Colors.amber : (i == 1 ? Colors.grey : (i == 2 ? Colors.brown : Colors.blueGrey))
                          )),
                        ),
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.transparent,
                          backgroundImage: NetworkImage(u['avatarUrl']?.toString().replaceAll('.svg', '.png') ?? ""),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(u['username'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                              Text(u['role'].toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 10)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("${u['tokenUsage']}", style: GoogleFonts.firaCode(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                            const Text("TOKENS", style: TextStyle(fontSize: 8, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: (i * 50).ms).slideX();
                },
              ),
    );
  }
}
