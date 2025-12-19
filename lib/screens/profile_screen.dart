import 'dart:io';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart'; // Untuk ambil gambar
import '../services/api_service.dart';
import '../widgets/retro_widgets.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? user;
  bool uploading = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() async {
    await ApiService.refreshProfile();
    if(mounted) setState(() => user = ApiService.user);
  }

  // FUNGSI GANTI FOTO
  void _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    
    if (image != null) {
      setState(() => uploading = true);
      try {
        await ApiService.uploadAvatar(File(image.path));
        _refresh();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Picture Updated!"), backgroundColor: Colors.green));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload Failed: $e"), backgroundColor: Colors.red));
      } finally {
        setState(() => uploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if(user == null) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      appBar: AppBar(
        title: const RetroText("USER PROFILE"),
        backgroundColor: const Color(0xFF0f172a),
        actions: [
          IconButton(
            icon: const Icon(FontAwesomeIcons.gear, size: 18),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CyberCard(
              child: Row(
                children: [
                  // AVATAR DENGAN TOMBOL EDIT
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.blueAccent, width: 2)
                        ),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.black,
                          backgroundImage: NetworkImage(user!['avatarUrl'].toString().replaceAll('.svg', '.png')),
                          child: uploading 
                            ? const CircularProgressIndicator(color: Colors.white) 
                            : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0, right: 0,
                        child: GestureDetector(
                          onTap: uploading ? null : _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RetroText(user!['username'], size: 16, color: Colors.white),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.2), 
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.blue)
                          ),
                          child: Text(user!['role'].toUpperCase(), 
                            style: GoogleFonts.firaCode(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                        ),
                        const SizedBox(height: 5),
                        DataText("STATUS: ${user!['isApproved'] ? 'APPROVED' : 'PENDING'}", 
                          size: 10, color: user!['isApproved'] ? Colors.green : Colors.amber),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.8,
              children: [
                _statCard("REQUESTS", "${user!['apiReqCount'] ?? 0}", Colors.cyan),
                _statCard("TOKENS", "${user!['tokenUsage'] ?? 0}", Colors.amber),
                _statCard("HEALTH", user!['healthStatus'] ?? "100%", Colors.pink),
                _statCard("LIMIT", "${user!['promptCount'] ?? 0}/100", Colors.purple),
              ],
            ),

            const SizedBox(height: 20),

            CyberCard(
              borderColor: Colors.amber,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const RetroText("DEVELOPER API KEY", size: 10, color: Colors.amber),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    color: Colors.black,
                    child: SelectableText(
                      user!['personalApiKey'] ?? "NOT GENERATED",
                      style: GoogleFonts.firaCode(fontSize: 12, color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[900]),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const RetroText("GENERATE NEW KEY", size: 10),
                      onPressed: () async {
                        await ApiService.post('/auth/generate-key', {});
                        _refresh();
                      },
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0f172a),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(8)
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RetroText(label, size: 8, color: Colors.grey),
          const SizedBox(height: 5),
          DataText(val, size: 16, color: color, isBold: true),
        ],
      ),
    );
  }
}
