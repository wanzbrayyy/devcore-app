import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Teks Retro Pixel
class RetroText extends StatelessWidget {
  final String text;
  final double size;
  final Color? color;
  final TextAlign align;
  final bool isBold;
  const RetroText(this.text, {super.key, this.size = 14, this.color, this.align = TextAlign.left, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Text(text, 
      textAlign: align,
      style: GoogleFonts.pressStart2p(
        fontSize: size, 
        color: color ?? Colors.white,
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal
      )
    );
  }
}

// Teks Data (Monospace/Robot)
class DataText extends StatelessWidget {
  final String text;
  final double size;
  final Color? color;
  final bool isBold;
  const DataText(this.text, {super.key, this.size = 14, this.color, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Text(text,
      style: GoogleFonts.firaCode(
        fontSize: size,
        color: color ?? Colors.white70,
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal
      ),
    );
  }
}

// Card Cyberpunk
class CyberCard extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final Color? bgColor;
  final EdgeInsets padding;
  const CyberCard({super.key, required this.child, this.borderColor = const Color(0xFF1e293b), this.bgColor, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor ?? const Color(0xFF0f172a),
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: borderColor.withOpacity(0.1), blurRadius: 10, spreadRadius: 1)]
      ),
      child: child,
    );
  }
}

// Input Field Keren
class CyberInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscure;
  final IconData? icon;
  final TextInputType type;

  const CyberInput({super.key, required this.label, required this.controller, this.obscure = false, this.icon, this.type = TextInputType.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RetroText(label, size: 10, color: Colors.blueAccent),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.blue.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(4)
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: type,
            style: GoogleFonts.firaCode(color: Colors.white),
            decoration: InputDecoration(
              prefixIcon: icon != null ? Icon(icon, color: Colors.grey, size: 18) : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}
