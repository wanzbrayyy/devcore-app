import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config.dart';

class CyberInput extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool obscure;
  final TextEditingController controller;

  const CyberInput({
    super.key, 
    required this.label, 
    required this.icon, 
    required this.controller, 
    this.obscure = false
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: AppColors.input,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(4)
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: GoogleFonts.roboto(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey, size: 18),
          hintText: label,
          hintStyle: GoogleFonts.pressStart2p(color: Colors.grey[700], fontSize: 10), // Retro hint
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        ),
      ),
    );
  }
}

class CyberButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const CyberButton({super.key, required this.text, required this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          padding: const EdgeInsets.symmetric(vertical: 18),
          elevation: 5,
          shadowColor: AppColors.accent.withOpacity(0.5)
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading 
          ? const SizedBox(height: 15, width: 15, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Text(text, style: GoogleFonts.pressStart2p(fontSize: 12)),
      ),
    );
  }
}
