import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../widgets/retro_widgets.dart';

class DocsScreen extends StatelessWidget {
  const DocsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const RetroText("DOCS"), backgroundColor: Colors.black),
      body: const Markdown(data: """
# DevCORE Manual

Welcome to the DevCORE Native Interface.

## Modules
* **Terminal**: Interact with AI using specific personas.
* **Demon Tools**: Advanced user management (Admin/Demon only).
* **IRC**: Global encrypted chat with other users.

## How to use
1. Use the terminal for tasks.
2. Claim daily rewards to increase token limit.
3. Check leaderboard for ranking.
      """),
    );
  }
}
