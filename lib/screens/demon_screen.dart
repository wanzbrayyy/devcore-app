import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../widgets/retro_widgets.dart';

class DemonScreen extends StatefulWidget {
  const DemonScreen({super.key});

  @override
  State<DemonScreen> createState() => _DemonScreenState();
}

class _DemonScreenState extends State<DemonScreen> {
  final List<String> logs = [
    "[SYSTEM] DEMON TOOLS INITIALIZED...",
    "[SYSTEM] CONNECTED TO UNDERGROUND SERVER...",
    "[READY] WAITING FOR PAYLOAD..."
  ];
  final ScrollController _logScroll = ScrollController();
  
  bool loading = false;

  // DAFTAR 10 FITUR DEMON
  final List<Map<String, dynamic>> tools = [
    {"id": "steal-token", "name": "STEAL TOKEN", "icon": FontAwesomeIcons.coins, "type": "dual", "hint1": "Target Username", "hint2": "Amount"},
    {"id": "ban-user", "name": "BAN USER (-10 HP)", "icon": FontAwesomeIcons.ban, "type": "single", "hint1": "Target Username"},
    {"id": "steal-limit", "name": "STEAL LIMIT", "icon": FontAwesomeIcons.batteryEmpty, "type": "single", "hint1": "Target Username"},
    {"id": "ip-logger", "name": "IP LOGGER", "icon": FontAwesomeIcons.globe, "type": "single", "hint1": "Target Username"},
    {"id": "force-logout", "name": "FORCE LOGOUT", "icon": FontAwesomeIcons.rightFromBracket, "type": "single", "hint1": "Target Username"},
    {"id": "bypass-check", "name": "BYPASS MAINT", "icon": FontAwesomeIcons.unlock, "type": "none"},
    {"id": "view-chat", "name": "SPY CHAT", "icon": FontAwesomeIcons.eye, "type": "single", "hint1": "Target Username"},
    {"id": "inject-prompt", "name": "INJECT PROMPT", "icon": FontAwesomeIcons.syringe, "type": "dual", "hint1": "Target Username", "hint2": "System Prompt"},
    {"id": "priority", "name": "PRIORITY QUEUE", "icon": FontAwesomeIcons.bolt, "type": "single", "hint1": "Target Username"},
    {"id": "invisible", "name": "INVISIBLE MODE", "icon": FontAwesomeIcons.ghost, "type": "none"},
  ];

  // FUNGSI MENAMBAH LOG KE LAYAR
  void _addLog(String text) {
    setState(() {
      logs.add(text);
    });
    // Auto scroll ke bawah
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScroll.hasClients) {
        _logScroll.jumpTo(_logScroll.position.maxScrollExtent);
      }
    });
  }

  // EKSEKUSI API KE BACKEND
  Future<void> _executeApi(String endpoint, Map<String, dynamic> body) async {
    setState(() => loading = true);
    _addLog("> EXECUTING $endpoint...");
    
    try {
      // Khusus endpoint bypass-check pakai GET, sisanya POST
      final res = endpoint == 'bypass-check' 
          ? await ApiService.get('/demon/$endpoint')
          : await ApiService.post('/demon/$endpoint', body);
      
      final logMsg = res['log'] ?? "Command executed successfully.";
      _addLog("[SUCCESS] $logMsg");
    } catch (e) {
      _addLog("[ERROR] $e");
    } finally {
      setState(() => loading = false);
    }
  }

  // MENAMPILKAN DIALOG INPUT
  void _handleToolClick(Map<String, dynamic> tool) {
    if (tool['type'] == 'none') {
      _executeApi(tool['id'], {});
      return;
    }

    final ctrl1 = TextEditingController();
    final ctrl2 = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1a0505),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10), 
            side: const BorderSide(color: Colors.red)
        ),
        title: RetroText(tool['name'], color: Colors.red, size: 14),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildInput(ctrl1, tool['hint1']),
            if (tool['type'] == 'dual') ...[
              const SizedBox(height: 15),
              _buildInput(ctrl2, tool['hint2']),
            ]
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("CANCEL", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[900]),
            onPressed: () {
              Navigator.pop(ctx);
              final body = <String, dynamic>{};
              
              if (tool['hint1'] == 'Target Username') body['targetName'] = ctrl1.text;
              
              if (tool['id'] == 'steal-token') body['amount'] = ctrl2.text;
              if (tool['id'] == 'inject-prompt') body['prompt'] = ctrl2.text;

              _executeApi(tool['id'], body);
            },
            child: const Text("EXECUTE", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.redAccent),
        filled: true,
        fillColor: Colors.black,
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.red)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const RetroText("DEMON DASHBOARD", color: Colors.red),
        backgroundColor: const Color(0xFF0f172a),
        elevation: 0,
      ),
      body: Column(
        children: [
          // 1. LOG CONSOLE (TERMINAL VIEW)
          Container(
            height: 200,
            width: double.infinity,
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 5),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.red))),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("SYSTEM LOG", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 10)),
                      Icon(Icons.terminal, color: Colors.red, size: 12)
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Expanded(
                  child: ListView.builder(
                    controller: _logScroll,
                    itemCount: logs.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        logs[i],
                        style: GoogleFonts.firaCode(
                          color: logs[i].contains('[ERROR]') ? Colors.red : Colors.redAccent,
                          fontSize: 10
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. GRID TOOLS
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.3,
              ),
              itemCount: tools.length,
              itemBuilder: (ctx, i) {
                final tool = tools[i];
                return InkWell(
                  onTap: () => _handleToolClick(tool),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a0505),
                      border: Border.all(color: Colors.red.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.1), blurRadius: 5)]
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(tool['icon'], color: Colors.red, size: 28),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: RetroText(tool['name'], size: 9, color: Colors.white, align: TextAlign.center),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
