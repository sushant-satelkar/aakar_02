import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme.dart';
import '../../providers/auth_provider.dart';
import '../../localization/app_localizations.dart';

/// 🔐 Login Screen — fully theme-adaptive (dark & light mode)
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _passwordVisible = false;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      // Always go to language selection after login.
      // WelcomeScreen will route to the correct dashboard afterwards.
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/language-selection',
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(auth.errorMessage ?? 'Login failed',
              style: GoogleFonts.inter(color: Colors.white))),
        ]),
        backgroundColor: const Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
    }
  }


  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    // ── Theme-adaptive colors ─────────────────────────────────────────────
    final cs = Theme.of(context).colorScheme;
    final onSurface = cs.onSurface;                        // dark text in light, light in dark
    final onSurfaceDim = onSurface.withValues(alpha: 0.6); // secondary / hints
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inputFill = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFF5F3FF);
    final inputBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : AppColors.primary.withValues(alpha: 0.25);

    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLogo(onSurface, onSurfaceDim),
                    const SizedBox(height: 36),
                    _buildCard(auth, onSurface, onSurfaceDim, inputFill, inputBorder, context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Logo ─────────────────────────────────────────────────────────────────

  Widget _buildLogo(Color onSurface, Color onSurfaceDim) {
    return Column(children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.45),
            blurRadius: 24, offset: const Offset(0, 8),
          )],
        ),
        child: const Center(child: Text('A',
            style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white))),
      ),
      const SizedBox(height: 14),
      ShaderMask(
        shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
        child: Text('A.A.K.A.R', style: GoogleFonts.outfit(
          fontSize: 30, fontWeight: FontWeight.w900,
          color: Colors.white, letterSpacing: 5,
        )),
      ),
      const SizedBox(height: 4),
      Text('AI Assistive Kit for Autism & Research',
          style: GoogleFonts.inter(fontSize: 12, color: onSurfaceDim, fontWeight: FontWeight.w500)),
    ]);
  }

  // ── Card ─────────────────────────────────────────────────────────────────

  Widget _buildCard(AuthProvider auth, Color onSurface, Color onSurfaceDim,
      Color inputFill, Color inputBorder, BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Welcome Back', textAlign: TextAlign.center,
              style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: onSurface)),
          const SizedBox(height: 4),
          Text('Sign in to continue', textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 14, color: onSurfaceDim)),
          const SizedBox(height: 28),

          // ── Email ──
          _field(
            controller: _emailController,
            hint: 'Email address',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            onSurface: onSurface, hintColor: onSurfaceDim,
            fillColor: inputFill, borderColor: inputBorder,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Email is required';
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 14),

          // ── Password ──
          _field(
            controller: _passwordController,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            obscure: !_passwordVisible,
            onSurface: onSurface, hintColor: onSurfaceDim,
            fillColor: inputFill, borderColor: inputBorder,
            suffixIcon: IconButton(
              icon: Icon(_passwordVisible
                  ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: onSurfaceDim, size: 20),
              onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
            ),
            validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
          ),
          const SizedBox(height: 8),

          // ── Forgot ──
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Password reset coming soon!'),
                behavior: SnackBarBehavior.floating,
              )),
              child: Text('Forgot Password?',
                  style: GoogleFonts.inter(color: AppColors.primary,
                      fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ),
          const SizedBox(height: 16),

          // ── Login Button ──
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: auth.isLoading ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: auth.isLoading
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : Text(translate('login'), style: GoogleFonts.outfit(
                      fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 24),

          // ── OR Divider ──
          Row(children: [
            Expanded(child: Divider(color: onSurfaceDim.withValues(alpha: 0.3))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('OR', style: GoogleFonts.inter(
                  color: onSurfaceDim, fontSize: 11,
                  fontWeight: FontWeight.w600, letterSpacing: 1.2)),
            ),
            Expanded(child: Divider(color: onSurfaceDim.withValues(alpha: 0.3))),
          ]),
          const SizedBox(height: 16),

          // ── Google ──
          OutlinedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: const Text('Google Sign-In'),
                content: const Text('Requires Firebase setup.\nAdd google-services.json to enable.'),
                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: inputBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 22, height: 22,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(
                      colors: [Color(0xFF4285F4), Color(0xFF34A853)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: const Center(child: Text('G',
                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800))),
              ),
              const SizedBox(width: 10),
              Text('Continue with Google',
                  style: GoogleFonts.inter(color: onSurface, fontSize: 15, fontWeight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(height: 28),

          // ── Sign Up Link ──
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text("Don't have an account? ",
                style: GoogleFonts.inter(color: onSurfaceDim, fontSize: 14)),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/signup'),
              child: Text(translate('signup'), style: GoogleFonts.inter(
                  color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
            ),
          ]),
        ]),
      ),
    );
  }

  // ── Field helper ─────────────────────────────────────────────────────────

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color onSurface,
    required Color hintColor,
    required Color fillColor,
    required Color borderColor,
    bool obscure = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: onSurface, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: hintColor, fontSize: 14),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: fillColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
    );
  }
}
