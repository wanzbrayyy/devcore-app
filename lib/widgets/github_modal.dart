import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'retro_widgets.dart';

class GitHubModal extends StatefulWidget {
  final Function(String) onImport;
  const GitHubModal({super.key, required this.onImport});

  @override
  State<GitHubModal> createState() => _GitHubModalState();
}

class _GitHubModalState extends State<GitHubModal> {
  final _repoCtrl = TextEditingController();
  List repos = [];
  List files = [];
  bool loading = false;
  int step = 1;
  String currentPath = "";
  Map? selectedRepo;
  List selectedFiles = [];

  void _fetchRepos() async {
    setState(() => loading = true);
    try {
      if (_repoCtrl.text.contains('/')) {
        // Direct Repo
        final parts = _repoCtrl.text.split('/');
        _selectRepo({'owner': parts[0], 'name': parts[1], 'full_name': _repoCtrl.text});
      } else {
        final res = await ApiService.get('/github/repos');
        setState(() { repos = res; step = 1; });
      }
    } catch(e) {
      // Fallback manual input if API fail
    }
    setState(() => loading = false);
  }

  void _selectRepo(Map repo) {
    setState(() { selectedRepo = repo; step = 2; currentPath = ""; files = []; });
    _fetchFiles();
  }

  void _fetchFiles([String path = ""]) async {
    setState(() => loading = true);
    try {
      final res = await ApiService.post('/github/content', {
        "owner": selectedRepo!['owner'],
        "repo": selectedRepo!['name'],
        "path": path
      });
      // Sort
      (res as List).sort((a,b) => (a['type'] == b['type'] ? 0 : (a['type'] == 'dir' ? -1 : 1)));
      setState(() { files = res; currentPath = path; });
    } catch(e) {}
    setState(() => loading = false);
  }

  void _toggleFile(Map file) {
    if(selectedFiles.contains(file)) selectedFiles.remove(file);
    else selectedFiles.add(file);
    setState((){});
  }

  void _import() async {
    setState(() => loading = true);
    String result = "[GITHUB: ${selectedRepo!['full_name']}]\n";
    for(var f in selectedFiles) {
      try {
        final content = await ApiService.post('/github/raw', {"downloadUrl": f['download_url']});
        result += "\nFile: ${f['path']}\n```${f['name'].split('.').last}\n$content\n```\n";
      } catch(e){}
    }
    widget.onImport(result);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0f172a),
      child: Container(
        height: 500,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const RetroText("GITHUB IMPORT", color: Colors.white),
              IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => Navigator.pop(context))
            ]),
            const Divider(),
            if(step == 1) ...[
              TextField(
                controller: _repoCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "user/repo (e.g. vuejs/core)",
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true, fillColor: Colors.black,
                  suffixIcon: IconButton(icon: const Icon(Icons.search, color: Colors.blue), onPressed: _fetchRepos)
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: loading ? const Center(child: CircularProgressIndicator()) : ListView.builder(
                  itemCount: repos.length,
                  itemBuilder: (ctx, i) => ListTile(
                    title: Text(repos[i]['full_name'], style: GoogleFonts.firaCode(color: Colors.white, fontSize: 12)),
                    onTap: () => _selectRepo(repos[i]),
                    trailing: const Icon(Icons.arrow_forward, color: Colors.grey, size: 14),
                  ),
                ),
              )
            ] else ...[
              Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => setState(() => step = 1)),
                Expanded(child: Text(currentPath.isEmpty ? "/" : currentPath, style: const TextStyle(color: Colors.blue)))
              ]),
              Expanded(
                child: loading ? const Center(child: CircularProgressIndicator()) : ListView.builder(
                  itemCount: files.length + (currentPath.isNotEmpty ? 1 : 0),
                  itemBuilder: (ctx, i) {
                    if(currentPath.isNotEmpty && i == 0) {
                      return ListTile(
                        leading: const Icon(Icons.folder, color: Colors.amber), title: const Text("..", style: TextStyle(color: Colors.white)),
                        onTap: () {
                          final p = currentPath.split('/'); p.removeLast(); _fetchFiles(p.join('/'));
                        },
                      );
                    }
                    final f = files[currentPath.isNotEmpty ? i-1 : i];
                    final isDir = f['type'] == 'dir';
                    return ListTile(
                      leading: isDir ? const Icon(Icons.folder, color: Colors.blue) : Checkbox(
                        value: selectedFiles.contains(f),
                        onChanged: (v) => _toggleFile(f),
                      ),
                      title: Text(f['name'], style: TextStyle(color: isDir ? Colors.blueAccent : Colors.white)),
                      onTap: isDir ? () => _fetchFiles(f['path']) : () => _toggleFile(f),
                    );
                  }
                ),
              ),
              ElevatedButton(
                onPressed: selectedFiles.isEmpty ? null : _import,
                child: Text("IMPORT ${selectedFiles.length} FILES"),
              )
            ]
          ],
        ),
      ),
    );
  }
}
