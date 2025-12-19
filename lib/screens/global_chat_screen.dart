import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart'; // Untuk Attachment
import '../services/api_service.dart';
import '../widgets/retro_widgets.dart';

class GlobalChatScreen extends StatefulWidget {
  const GlobalChatScreen({super.key});
  @override
  State<GlobalChatScreen> createState() => _GlobalChatScreenState();
}

class _GlobalChatScreenState extends State<GlobalChatScreen> {
  List msgs = [];
  final _ctrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  Timer? _timer;
  bool isSending = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _load(true);
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _load(false));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load(bool firstTime) async {
    try {
      final res = await ApiService.get('/game/chat');
      if (mounted) {
        if (res is List) {
          if (firstTime || res.length != msgs.length) {
            setState(() {
              msgs = res;
              isLoading = false;
            });
            if (firstTime) Future.delayed(const Duration(milliseconds: 200), _scrollToBottom);
          }
        }
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
    }
  }

  // SEND TEXT MESSAGE
  void _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || isSending) return;

    setState(() => isSending = true);
    
    // UI Optimis
    _addTempMessage(text);
    _ctrl.clear();
    _scrollToBottom();

    try {
      await ApiService.post('/game/chat', {"content": text});
      _load(false);
    } catch(e) {
      _showError("Failed to send text");
    } finally {
      if(mounted) setState(() => isSending = false);
    }
  }

  // SEND IMAGE / GIF (From Gallery or Keyboard)
  void _sendMedia(String url) async {
    // Pesan berisi URL gambar dianggap sebagai media
    await ApiService.post('/game/chat', {"content": url});
    _load(false);
  }

  // HANDLE KEYBOARD GIF/STICKER INSERTION
  void _handleContentInsertion(ContentInsertionConfiguration config) async {
      // Fitur ini belum stabil di semua versi Flutter stable tanpa setup Native Android.
      // Namun jika keyboard mengirim teks URL (Giphy link), ini akan jalan.
      // Jika mengirim bytes, kita perlu menangkapnya.
      // Untuk implementasi paling aman di VPS environment ini:
      // Kita anggap Gboard mengirim link gambar (Rich Content) atau kita gunakan Attachment button.
  }

  // HANDLE ATTACHMENT (Gallery)
  void _pickImage() async {
    final ImagePicker picker = ImagePicker();
    // Pick GIF or Image
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
        setState(() => isSending = true);
        try {
            // Upload ke Backend
            String url = await ApiService.uploadChatMedia(file: File(image.path));
            // Kirim URL ke Chat
            _sendMedia(url);
        } catch (e) {
            _showError("Failed to upload image");
        } finally {
            setState(() => isSending = false);
        }
    }
  }

  void _addTempMessage(String content) {
      final tempMsg = {
        "_id": "temp_${DateTime.now().millisecondsSinceEpoch}",
        "username": ApiService.user?['username'] ?? "Me",
        "role": ApiService.user?['role'] ?? "user",
        "content": content,
        "timestamp": DateTime.now().toIso8601String(),
        "avatarUrl": ApiService.user?['avatarUrl']
      };
      setState(() => msgs.add(tempMsg));
  }

  void _showError(String msg) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const RetroText("#GLOBAL-IRC", color: Colors.greenAccent),
        backgroundColor: const Color(0xFF0f172a),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.people, size: 16, color: Colors.grey),
                const SizedBox(width: 5),
                DataText("${msgs.length}", size: 12, color: Colors.white),
              ],
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.green))
              : msgs.isEmpty
                  ? Center(child: Text("No messages yet.", style: GoogleFonts.firaCode(color: Colors.grey)))
                  : ListView.builder(
                      controller: _scrollCtrl,
                      itemCount: msgs.length,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                      itemBuilder: (ctx, i) {
                        final m = msgs[i];
                        final isMe = m['username'] == ApiService.user?['username'];
                        final isSystem = m['username'] == 'SYSTEM';
                        
                        String avatarUrl = m['avatarUrl']?.toString().replaceAll('.svg', '.png') 
                            ?? "https://api.dicebear.com/7.x/avataaars/png?seed=${m['username']}";

                        if(isSystem) {
                           return Center(
                             child: Container(
                               margin: const EdgeInsets.symmetric(vertical: 10),
                               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                               decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
                               child: Text(m['content'], style: const TextStyle(color: Colors.grey, fontSize: 10)),
                             ),
                           );
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: Row(
                            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if(!isMe) 
                                CircleAvatar(radius: 14, backgroundImage: NetworkImage(avatarUrl), backgroundColor: Colors.transparent),
                              if(!isMe) const SizedBox(width: 8),

                              Flexible(
                                child: Column(
                                  crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                  children: [
                                    if(!isMe) 
                                      Padding(
                                        padding: const EdgeInsets.only(left: 2, bottom: 2),
                                        child: Text(m['username'], style: TextStyle(fontSize: 10, color: _getRoleColor(m['role']), fontWeight: FontWeight.bold)),
                                      ),

                                    // MESSAGE BUBBLE (TEXT OR IMAGE)
                                    _buildMessageContent(m['content'], isMe),
                                    
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2, right: 2, left: 2),
                                      child: Text(_formatTime(m['timestamp']), style: const TextStyle(color: Colors.grey, fontSize: 9)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
          ),
          
          // INPUT AREA
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFF0f172a),
              border: Border(top: BorderSide(color: Color(0xFF1e293b)))
            ),
            child: Row(
              children: [
                // ATTACHMENT BUTTON (FOR STICKER/GIF/IMAGE)
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.blueAccent),
                  onPressed: _pickImage,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: GoogleFonts.roboto(color: Colors.white, fontSize: 14),
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.send,
                    
                    decoration: const InputDecoration(
                      hintText: "Message...",
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.black26,
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20)), borderSide: BorderSide.none),
                      contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _send(),
                    
                    // HANDLE KEYBOARD GIF INSERTION (Basic Support)
                    contentInsertionConfiguration: ContentInsertionConfiguration(
                      onContentInserted: (content) async {
                         // Jika keyboard mengirim URI/Bytes
                         if (content.hasData) {
                            try {
                                setState(() => isSending = true);
                                // Upload bytes dari keyboard
                                String url = await ApiService.uploadChatMedia(bytes: content.data!, filename: 'keyboard_sticker.png');
                                _sendMedia(url);
                            } catch(e) { _showError("Failed to upload sticker"); }
                            finally { setState(() => isSending = false); }
                         }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                
                GestureDetector(
                  onTap: isSending ? null : _send,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: isSending ? Colors.grey : Colors.green, shape: BoxShape.circle),
                    child: isSending 
                      ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send, color: Colors.white, size: 18),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  // WIDGET RENDER KONTEN (TEKS / GAMBAR)
  Widget _buildMessageContent(String content, bool isMe) {
    // Cek apakah konten adalah URL Gambar/GIF (Basic Check)
    bool isImage = content.startsWith('http') && 
       (content.endsWith('.png') || content.endsWith('.jpg') || content.endsWith('.jpeg') || content.endsWith('.gif') || content.endsWith('.webp') || content.contains('/uploads/chat/'));

    if (isImage) {
        return Container(
            constraints: const BoxConstraints(maxWidth: 250),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isMe ? Colors.blue : Colors.grey.shade800)
            ),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                    content,
                    loadingBuilder: (c, child, p) => p == null ? child : Container(height: 150, width: 150, color: Colors.black, child: const Center(child: CircularProgressIndicator())),
                    errorBuilder: (c,e,s) => const Padding(padding: EdgeInsets.all(10), child: Text("[Image Error]", style: TextStyle(color: Colors.red))),
                ),
            ),
        );
    }

    // Teks Biasa
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFF1d4ed8) : const Color(0xFF1e293b),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
          bottomLeft: isMe ? const Radius.circular(12) : const Radius.circular(2),
          bottomRight: isMe ? const Radius.circular(2) : const Radius.circular(12),
        ),
      ),
      child: Text(content, style: GoogleFonts.roboto(color: Colors.white, fontSize: 14)),
    );
  }

  Color _getRoleColor(String? role) {
    if (role == 'admin') return Colors.amber;
    if (role == 'demon') return Colors.red;
    return Colors.blueAccent;
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return "";
    try {
      final dt = DateTime.parse(timestamp).toLocal();
      return "${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
    } catch (e) { return ""; }
  }
}
