import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config.dart';
import '../widgets/cyber_widgets.dart';
import '../services/api_service.dart';
import 'home_screen.dart'; // Nanti dibuat

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // Toggle State: 0 = Password, 1 = SSEO (Shield)
  int _authMode = 0; 
  bool _isLogin = true; // Login vs Register
  bool _loading = false;

  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _aiCtrl = TextEditingController();
  final _devCtrl = TextEditingController();

  void _submit() async {
    setState(() => _loading = true);
    try {
      if (_isLogin) {
        await ApiService.login(_userCtrl.text, _passCtrl.text);
      } else {
        await ApiService.register(_userCtrl.text, _passCtrl.text, _aiCtrl.text, _devCtrl.text);
        setState(() => _isLogin = true); // Switch to login after register
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Account Created! Please Login.")));
        setState(() => _loading = false);
        return; 
      }
      
      // Success Login
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString()), 
        backgroundColor: Colors.red
      ));
    } finally {
      if(mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // HEADER TITLE (Sesuai Web)
              Text(
                _isLogin ? "PASSWORD AUTH" : "NEW IDENTITY",
                style: GoogleFonts.pressStart2p(
                  fontSize: 18, 
                  color: Colors.white,
                  shadows: [const Shadow(color: AppColors.primary, blurRadius: 10)]
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              // TOGGLE BUTTONS (Key vs Shield)
              if (_isLogin) 
                Container(
                  margin: const EdgeInsets.only(bottom: 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _toggleBtn(0, FontAwesomeIcons.key),
                      const SizedBox(width: 15),
                      _toggleBtn(1, FontAwesomeIcons.shieldHalved),
                    ],
                  ),
                ),

              // CARD CONTAINER
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.transparent, // Clean look
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    CyberInput(
                      label: "USERNAME", 
                      icon: FontAwesomeIcons.user, 
                      controller: _userCtrl
                    ),
                    
                    if (_authMode == 0) // Password Mode
                      CyberInput(
                        label: "PASSWORD", 
                        icon: FontAwesomeIcons.lock, 
                        controller: _passCtrl, 
                        obscure: true
                      ).animate().fadeIn(),

                    if (_authMode == 1) // SSEO Mode (Placeholder)
                      CyberInput(
                        label: "ACCESS CODE", 
                        icon: FontAwesomeIcons.barcode, 
                        controller: _passCtrl // Reuse controller for code
                      ).animate().fadeIn(),

                    // Register Fields
                    if (!_isLogin) ...[
                      CyberInput(label: "REQ AI NAME", icon: FontAwesomeIcons.robot, controller: _aiCtrl),
                      CyberInput(label: "REQ DEV NAME", icon: FontAwesomeIcons.code, controller: _devCtrl),
                    ],

                    const SizedBox(height: 20),
                    
                    CyberButton(
                      text: _isLogin ? "LOGIN" : "REGISTER", 
                      onPressed: _submit,
                      isLoading: _loading,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              
              // REGISTER LINK
              TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(
                  _isLogin ? "Register New Identity" : "Back to Login",
                  style: GoogleFonts.roboto(color: AppColors.accent, decoration: TextDecoration.underline),
                ),
              )
            ],
          ).animate().slideY(begin: 0.1, duration: 500.ms).fadeIn(),
        ),
      ),
    );
  }

  Widget _toggleBtn(int index, IconData icon) {
    bool isActive = _authMode == index;
    return GestureDetector(
      onTap: () => setState(() => _authMode = index),
      child: Container(
        width: 50, height: 40,
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.input,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: isActive ? AppColors.accent : AppColors.border),
          boxShadow: isActive ? [const BoxShadow(color: AppColors.primary, blurRadius: 8)] : []
        ),
        child: Icon(icon, color: isActive ? Colors.white : Colors.grey, size: 16),
      ),
    );
  }
}
