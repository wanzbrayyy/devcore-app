import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart'; // IMPORT DITAMBAHKAN
import '../widgets/retro_widgets.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool sseoEnabled = false;
  final _codeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    sseoEnabled = ApiService.user?['sseoEnabled'] ?? false;
    _codeCtrl.text = ApiService.user?['sseoCode'] ?? "";
  }

  void _save() async {
    try {
      await ApiService.post('/auth/settings', {
        "sseoEnabled": sseoEnabled,
        "sseoCodeNew": _codeCtrl.text
      });
      await ApiService.refreshProfile();
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Settings Saved")));
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const RetroText("SYSTEM CONFIG"), backgroundColor: const Color(0xFF0f172a)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const RetroText("VISUALS", color: Colors.blue),
          const Divider(),
          SwitchListTile(value: true, onChanged: (v){}, title: const Text("Dark Mode"), secondary: const Icon(Icons.dark_mode)),
          SwitchListTile(value: false, onChanged: (v){}, title: const Text("Retro Font Global"), secondary: const Icon(Icons.font_download)),
          const SizedBox(height: 20),
          const RetroText("SECURITY", color: Colors.red),
          const Divider(),
          
          // SSEO SWITCH
          CyberCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: const RetroText("ENABLE SSEO", size: 10),
                  subtitle: const DataText("Login with 6-digit code", size: 10),
                  value: sseoEnabled,
                  activeColor: Colors.red,
                  onChanged: (v) {
                    setState(() => sseoEnabled = v);
                    _save();
                  },
                ),
                if(sseoEnabled)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(child: CyberInput(label: "ACCESS CODE", controller: _codeCtrl, type: TextInputType.number)),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.save, color: Colors.green),
                          onPressed: _save,
                        )
                      ],
                    ),
                  )
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // 2FA INFO
          CyberCard(
            borderColor: Colors.blue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RetroText("2-FACTOR AUTH", size: 10, color: Colors.blue),
                const SizedBox(height: 10),
                const DataText("Secret Key for Authenticator:", size: 10),
                const SizedBox(height: 5),
                SelectableText(
                  ApiService.user?['twoFactorSecret'] ?? "LOADING...",
                  style: GoogleFonts.firaCode(fontSize: 16, color: Colors.amber, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const DataText("Copy this key to Google Authenticator.", size: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
