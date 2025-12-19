import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'retro_widgets.dart';

class CodeCard extends StatefulWidget {
  final String content;
  const CodeCard({super.key, required this.content});

  @override
  State<CodeCard> createState() => _CodeCardState();
}

class _CodeCardState extends State<CodeCard> {
  bool isExpanded = true;
  bool copied = false;

  String get language {
    final match = RegExp(r'^```(\w+)').firstMatch(widget.content);
    return match?.group(1)?.toUpperCase() ?? 'CODE';
  }

  String get cleanCode {
    return widget.content.replaceAll(RegExp(r'^```\w*\n?'), '').replaceAll(RegExp(r'```$'), '').trim();
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: cleanCode));
    setState(() => copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if(mounted) setState(() => copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF000000),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => isExpanded = !isExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1e3a8a).withOpacity(0.4),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.code, size: 14, color: Colors.blue),
                      const SizedBox(width: 8),
                      RetroText(language, size: 10, color: Colors.blueAccent),
                    ],
                  ),
                  Row(
                    children: [
                      if(copied) const Text("COPIED! ", style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                      InkWell(
                        onTap: _copy,
                        child: const Icon(Icons.copy, size: 14, color: Colors.white70),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
          // Body
          if (isExpanded)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SelectableText(
                  cleanCode,
                  style: GoogleFonts.firaCode(fontSize: 12, color: const Color(0xFFa5b4fc)),
                ),
              ),
            )
        ],
      ),
    );
  }
}
