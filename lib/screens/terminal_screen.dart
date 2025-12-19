import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../services/api_service.dart';
import '../widgets/retro_widgets.dart';
import '../widgets/code_card.dart';
import '../widgets/github_modal.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});
  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<Map<String, String>> messages = [];
  List sessions = [];
  String? currentSessionId;
  final _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool isTyping = false;
  String currentAiName = "DevCORE";
  bool showOnboarding = false;

  @override
  void initState() {
    super.initState();
    currentAiName = ApiService.user?['aiName'] ?? "DevCORE";
    _checkOnboarding();
    _loadSessions();
  }

  void _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('onboarding_seen') != true) {
      setState(() => showOnboarding = true);
    }
  }

  void _closeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    setState(() => showOnboarding = false);
  }

  void _loadSessions() async {
    try {
      final dynamic data = await ApiService.get('/chat/sessions');
      if (mounted) {
        // Pastikan data adalah List sebelum di-assign
        setState(() => sessions = (data is List) ? data : []);
        
        if (sessions.isNotEmpty && currentSessionId == null) {
          _loadSession(sessions[0]['_id']);
        }
      }
    } catch (e) {
      // Silent error for sessions
    }
  }

  void _loadSession(String id) async {
    setState(() => currentSessionId = id);
    // Find session locally
    final sess = sessions.firstWhere((s) => s['_id'] == id, orElse: () => null);
    if (sess != null && sess['messages'] != null) {
      setState(() {
        messages = (sess['messages'] as List).map((e) => {
          "role": e['role'].toString(),
          "content": e['content'].toString()
        }).toList();
      });
      _scrollToBottom();
    }
  }

  Future<void> _newSession() async {
    try {
      final res = await ApiService.post('/chat/sessions', {"title": "New Operation"});
      if (mounted) {
        setState(() {
          sessions.insert(0, res);
          currentSessionId = res['_id'];
          messages = [];
        });
        Navigator.pop(context); 
      }
    } catch (e) {}
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
    });
  }

  // LOGIKA UPLOAD GAMBAR
  void _handleImageUpload() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      final bytes = await File(image.path).readAsBytes();
      final base64Image = "data:image/png;base64,${base64Encode(bytes)}";
      
      final payload = jsonEncode({
        "text": "Analyze this image: ${image.name}",
        "image": base64Image
      });
      
      _inputCtrl.text = "[Uploading Image...]";
      _sendMessage(text: payload, isImage: true);
      _inputCtrl.clear();
    }
  }

  // LOGIKA UPLOAD FILE
  void _handleFileUpload() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();

      if (result != null) {
        File file = File(result.files.single.path!);
        String content = await file.readAsString();
        String prompt = "[FILE: ${result.files.single.name}]\nAnalyze this content:\n```\n$content\n```";
        
        _inputCtrl.text = "[File: ${result.files.single.name}]";
        _sendMessage(text: prompt);
        _inputCtrl.clear();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to read file"), backgroundColor: Colors.red));
    }
  }

  void _regenerateResponse() {
    if (messages.isEmpty || isTyping) return;

    // Cari pesan user terakhir
    int lastUserMsgIndex = -1;
    for (int i = messages.length - 1; i >= 0; i--) {
      if (messages[i]['role'] == 'user') {
        lastUserMsgIndex = i;
        break;
      }
    }
    
    if (lastUserMsgIndex != -1) {
      final lastMsgContent = messages[lastUserMsgIndex]['content'];
      
      // Hapus pesan AI setelahnya
      if (lastUserMsgIndex < messages.length - 1) {
        setState(() {
          messages.removeRange(lastUserMsgIndex + 1, messages.length);
        });
      }
      
      // Kirim ulang (Regenerate)
      _sendMessage(text: lastMsgContent, isRegen: true);
    }
  }

  // LOGIKA KIRIM PESAN (YANG DIPERBAIKI)
  void _sendMessage({String? text, bool isRegen = false, bool isImage = false}) async {
    final txt = text ?? _inputCtrl.text;
    if (txt.isEmpty) return;
    
    if (currentSessionId == null) await _newSession();

    setState(() {
      if (!isRegen) {
         messages.add({"role": "user", "content": isImage ? "[IMAGE SENT] Analyzing..." : txt});
         _inputCtrl.clear();
      }
      isTyping = true;
    });
    _scrollToBottom();

    try {
      messages.add({"role": "model", "content": "..."});
      
      final res = await ApiService.post('/chat/send', {
        "message": txt,
        "sessionId": currentSessionId,
        "isImage": isImage
      });
      
      // --- BAGIAN FIXED (HANDLING STRING VS MAP) ---
      String fullText = "";
      
      // Cek tipe data respon dari server
      if (res is Map && res.containsKey('response')) {
        fullText = res['response'].toString();
      } else {
        // Jika raw string (mode hybrid stream backend)
        fullText = res.toString();
      }

      // Bersihkan jika kosong
      if (fullText.isEmpty) fullText = "[NO DATA RECEIVED]";

      String buffer = "";
      
      // Efek Mengetik
      for (int i = 0; i < fullText.length; i++) {
        await Future.delayed(const Duration(milliseconds: 1));
        buffer += fullText[i];
        if (mounted) setState(() => messages.last['content'] = buffer);
        if (i % 20 == 0) _scrollToBottom();
      }
      _loadSessions(); 
    } catch (e) {
      if(mounted) setState(() => messages.last['content'] = "[ERROR]: ${e.toString()}");
    } finally {
      if(mounted) setState(() => isTyping = false);
      _scrollToBottom();
    }
  }

  // CONTENT PARSER (Text vs Code Block)
  List<Map<String, String>> _parseContent(String text) {
    List<Map<String, String>> parts = [];
    final regex = RegExp(r'```[\s\S]*?```');
    int lastIndex = 0;
    
    // Fallback: jika code block belum tertutup (sedang typing), tutup paksa
    String safeText = text;
    if (isTyping && text.contains('```') && text.split('```').length % 2 == 0) {
      safeText += '\n```'; 
    }

    for (final match in regex.allMatches(safeText)) {
      if (match.start > lastIndex) {
        parts.add({'type': 'text', 'val': safeText.substring(lastIndex, match.start)});
      }
      parts.add({'type': 'code', 'val': match.group(0)!});
      lastIndex = match.end;
    }
    if (lastIndex < safeText.length) {
      parts.add({'type': 'text', 'val': safeText.substring(lastIndex)});
    }
    return parts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0f172a),
        leading: IconButton(
          icon: const Icon(FontAwesomeIcons.folderOpen, color: Colors.amber),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: RetroText("$currentAiName@TERM", size: 12, color: Colors.blueAccent),
        actions: [
          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => messages.clear())),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF020617),
        child: Column(
          children: [
            Container(
              height: 100, color: const Color(0xFF0f172a),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.all(20),
              child: const RetroText("ACTIVE SESSIONS", size: 12, color: Colors.white),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: sessions.length,
                itemBuilder: (ctx, i) {
                  final s = sessions[i];
                  final isActive = s['_id'] == currentSessionId;
                  return ListTile(
                    tileColor: isActive ? Colors.blue.withOpacity(0.2) : null,
                    leading: const Icon(FontAwesomeIcons.terminal, size: 16, color: Colors.grey),
                    title: Text(s['title'], maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.firaCode(fontSize: 12, color: isActive ? Colors.blue : Colors.white)),
                    onTap: () {
                      _loadSession(s['_id']);
                      Navigator.pop(context);
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 16, color: Colors.red),
                      onPressed: () async {
                        await ApiService.delete('/chat/sessions/${s['_id']}');
                        _loadSessions();
                      },
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: const Size(double.infinity, 50)),
                icon: const Icon(Icons.add),
                label: const RetroText("NEW OPERATION", size: 10),
                onPressed: _newSession,
              ),
            )
          ],
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(15),
                  itemCount: messages.length,
                  itemBuilder: (ctx, i) {
                    final msg = messages[i];
                    final isUser = msg['role'] == 'user';
                    final isLastAi = !isUser && i == messages.length - 1 && !isTyping;
                    
                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 5),
                            padding: const EdgeInsets.all(12),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.88),
                            decoration: BoxDecoration(
                              color: isUser ? const Color(0xFF1e3a8a).withOpacity(0.3) : const Color(0xFF1e293b),
                              border: Border.all(color: isUser ? Colors.blue : Colors.grey.shade800),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(12),
                                topRight: const Radius.circular(12),
                                bottomLeft: isUser ? const Radius.circular(12) : Radius.zero,
                                bottomRight: isUser ? Radius.zero : const Radius.circular(12),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(isUser ? "USER" : currentAiName, 
                                  style: GoogleFonts.pressStart2p(fontSize: 8, color: isUser ? Colors.blue : Colors.green)),
                                const SizedBox(height: 8),
                                
                                // RENDERER KONTEN PINTAR
                                ..._parseContent(msg['content']!).map((part) {
                                  if (part['type'] == 'code') {
                                    return CodeCard(content: part['val']!);
                                  }
                                  return SelectableText(
                                    part['val']!,
                                    style: GoogleFonts.firaCode(color: Colors.white, fontSize: 13, height: 1.5),
                                  );
                                }),
                              ],
                            ),
                          ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.1),

                          if (isLastAi)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InkWell(
                                onTap: _regenerateResponse,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.refresh, size: 12, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text("Regenerate", style: GoogleFonts.firaCode(fontSize: 10, color: Colors.grey)),
                                  ],
                                ),
                              ),
                            )
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                color: const Color(0xFF0f172a),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(FontAwesomeIcons.github, color: Colors.white),
                      onPressed: () => showDialog(context: context, builder: (_) => GitHubModal(onImport: (txt) {
                        Navigator.pop(context);
                        _sendMessage(text: txt);
                      })),
                    ),
                    IconButton(
                      icon: const Icon(Icons.image, color: Colors.blueAccent),
                      onPressed: _handleImageUpload,
                    ),
                    IconButton(
                      icon: const Icon(Icons.attach_file, color: Colors.green),
                      onPressed: _handleFileUpload,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        style: GoogleFonts.firaCode(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Enter command...",
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors.black,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FloatingActionButton.small(
                      backgroundColor: Colors.blue,
                      onPressed: isTyping ? null : () => _sendMessage(),
                      child: Icon(FontAwesomeIcons.paperPlane, size: 14, color: isTyping ? Colors.grey : Colors.white),
                    )
                  ],
                ),
              )
            ],
          ),
          
          // ONBOARDING MODAL
          if (showOnboarding)
            Container(
              color: Colors.black87,
              child: Center(
                child: CyberCard(
                  borderColor: Colors.blue,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const RetroText("SYSTEM READY", size: 16, color: Colors.blue),
                      const SizedBox(height: 20),
                      const Text("• Type commands to interact with AI.\n• Use Sidebar for Multiple Sessions.\n• Tap GitHub Icon to import Repos.", style: TextStyle(color: Colors.white)),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _closeOnboarding,
                        child: const Text("ACKNOWLEDGE"),
                      )
                    ],
                  ),
                ),
              ),
            )
        ],
      ),
    );
  }
}
