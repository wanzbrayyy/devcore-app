import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/api_service.dart';
import '../widgets/retro_widgets.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  List users = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => ApiService.get('/admin/users').then((data) => setState(() => users = data));

  void _approve(String id, bool status) async {
    await ApiService.post('/admin/approve', {"userId": id, "approve": status});
    _load();
  }

  // DIALOG EDIT USER LENGKAP
  void _editUser(Map user) {
      final roleCtrl = TextEditingController(text: user['role']);
      final coinCtrl = TextEditingController(text: user['coins']?.toString() ?? '0');
      final limitCtrl = TextEditingController(text: user['tokenLimit']?.toString() ?? '10000');

      showDialog(context: context, builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF0f172a),
          title: RetroText("EDIT: ${user['username']}", size: 12),
          content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                  TextField(controller: roleCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Role (user, premium, demon, admin)")),
                  TextField(controller: coinCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Coins")),
                  TextField(controller: limitCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Token Limit")),
              ],
          ),
          actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
              ElevatedButton(
                  onPressed: () async {
                      await ApiService.post('/admin/update-user', {
                          "userId": user['_id'],
                          "role": roleCtrl.text,
                          "coins": coinCtrl.text,
                          "tokenLimit": limitCtrl.text
                      });
                      Navigator.pop(ctx);
                      _load();
                  },
                  child: const Text("SAVE")
              )
          ],
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const RetroText("ADMIN PANEL", color: Colors.amber), backgroundColor: Colors.black),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (ctx, i) {
          final u = users[i];
          return Card(
            color: const Color(0xFF0f172a),
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(FontAwesomeIcons.user, color: Colors.amber),
              title: Text(u['username'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("${u['role']} | Coins: ${u['coins'] ?? 0}"),
              onTap: () => _editUser(u), // Klik untuk edit
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if(!u['isApproved'])
                    IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => _approve(u['_id'], true)),
                  IconButton(icon: const Icon(Icons.block, color: Colors.red), onPressed: () => _approve(u['_id'], false)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
