import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme.dart';
import '../../providers/auth_provider.dart';
import '../../localization/app_localizations.dart';

/// 📝 Sign-Up Screen — fully theme-adaptive (dark & light mode)
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  String _selectedRole = '';

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  static const _roles = [
    _RoleOption('child', 'Child', '🧒', 'I am learning about emotions'),
    _RoleOption('parent', 'Parent', '👨‍👩‍👧', 'Supporting my child at home'),
    _RoleOption('teacher', 'Teacher', '👩‍🏫', 'Supporting child in classroom'),
    _RoleOption('therapist', 'Therapist', '🩺', 'Professional therapeutic care'),
  ];

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final auth = context.read<AuthProvider>();
    if (_selectedRole.isEmpty) { _showError('Please select your role'); return; }
    if (!_formKey.currentState!.validate()) return;

    final success = await auth.register(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      role: _selectedRole,
    );
    if (!mounted) return;

    // Cache context-dependent objects before async gap
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (success) {
      // ✅ Clear auto-session so user must explicitly log in
      await auth.logout();
      if (!mounted) return;

      // Show success snackbar
      messenger.showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Account created! Please log in.',
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ]),
        backgroundColor: const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));

      // Redirect to login page
      navigator.pushReplacementNamed('/login');
    } else {
      _showError(auth.errorMessage ?? 'Registration failed. Try again.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(msg, style: GoogleFonts.inter(color: Colors.white))),
        ]),
        backgroundColor: const Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    // ── Theme-adaptive colors ─────────────────────────────────────────────
    final cs = Theme.of(context).colorScheme;
    final onSurface = cs.onSurface;
    final onSurfaceDim = onSurface.withValues(alpha: 0.6);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inputFill = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFF5F3FF);
    final inputBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : AppColors.primary.withValues(alpha: 0.25);
    final roleBg = isDark
        ? AppColors.surfaceLight.withValues(alpha: 0.5)
        : Colors.white;

    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(children: [
                _buildHeader(onSurface),
                const SizedBox(height: 28),
                GlassCard(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text('Create Account', textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w800, color: onSurface)),
                      const SizedBox(height: 4),
                      Text('Join the AAKAR community', textAlign: TextAlign.center,
                          style: GoogleFonts.inter(fontSize: 13, color: onSurfaceDim)),
                      const SizedBox(height: 24),

                      _field(_nameController, 'Full name', Icons.person_outline_rounded,
                          onSurface, onSurfaceDim, inputFill, inputBorder,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null),
                      const SizedBox(height: 12),
                      _field(_emailController, 'Email address', Icons.mail_outline_rounded,
                          onSurface, onSurfaceDim, inputFill, inputBorder,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Email is required';
                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return 'Enter a valid email';
                            return null;
                          }),
                      const SizedBox(height: 12),
                      _field(_passwordController, 'Password', Icons.lock_outline_rounded,
                          onSurface, onSurfaceDim, inputFill, inputBorder,
                          obscure: !_passwordVisible,
                          suffix: _eye(_passwordVisible, () => setState(() => _passwordVisible = !_passwordVisible), onSurfaceDim),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Password is required';
                            if (v.length < 8) return 'Minimum 8 characters';
                            if (!v.contains(RegExp(r'[A-Z]'))) return '1 uppercase letter required';
                            if (!v.contains(RegExp(r'[0-9]'))) return '1 number required';
                            return null;
                          }),
                      const SizedBox(height: 12),
                      _field(_confirmPasswordController, 'Confirm password', Icons.lock_outline_rounded,
                          onSurface, onSurfaceDim, inputFill, inputBorder,
                          obscure: !_confirmPasswordVisible,
                          suffix: _eye(_confirmPasswordVisible, () => setState(() => _confirmPasswordVisible = !_confirmPasswordVisible), onSurfaceDim),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Confirm your password';
                            if (v != _passwordController.text) return 'Passwords do not match';
                            return null;
                          }),

                      const SizedBox(height: 26),
                      _buildRoleSection(onSurface, onSurfaceDim, roleBg),
                      const SizedBox(height: 26),

                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: auth.isLoading ? null : _handleSignUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: auth.isLoading
                              ? const SizedBox(width: 22, height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : Text(translate('signup'), style: GoogleFonts.outfit(
                                  fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('Already have an account? ',
                            style: GoogleFonts.inter(color: onSurfaceDim, fontSize: 14)),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(translate('login'), style: GoogleFonts.inter(
                              color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                      ]),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(Color onSurface) {
    return Column(children: [
      Container(
        width: 68, height: 68,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.45),
            blurRadius: 20, offset: const Offset(0, 6),
          )],
        ),
        child: const Center(child: Text('A',
            style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white))),
      ),
      const SizedBox(height: 10),
      ShaderMask(
        shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
        child: Text('A.A.K.A.R', style: GoogleFonts.outfit(
          fontSize: 26, fontWeight: FontWeight.w900,
          color: Colors.white, letterSpacing: 4,
        )),
      ),
    ]);
  }

  // ── Role Section ─────────────────────────────────────────────────────────

  Widget _buildRoleSection(Color onSurface, Color onSurfaceDim, Color roleBg) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Select Your Role', style: GoogleFonts.outfit(
          fontSize: 16, fontWeight: FontWeight.w700, color: onSurface)),
      const SizedBox(height: 3),
      Text('Personalises your AAKAR experience',
          style: GoogleFonts.inter(fontSize: 12, color: onSurfaceDim)),
      const SizedBox(height: 14),
      ...(_roles.map((r) => _buildRoleCard(r, onSurface, onSurfaceDim, roleBg))),
    ]);
  }

  Widget _buildRoleCard(_RoleOption role, Color onSurface, Color onSurfaceDim, Color roleBg) {
    final isSelected = _selectedRole == role.value;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = role.value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.18) : roleBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.25),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Text(role.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(role.label, style: GoogleFonts.outfit(
                fontSize: 14, fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.primary : onSurface)),
            Text(role.description, style: GoogleFonts.inter(
                fontSize: 11, color: onSurfaceDim)),
          ])),
          if (isSelected)
            const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
        ]),
      ),
    );
  }

  // ── Field & eye helpers ───────────────────────────────────────────────────

  Widget _field(
    TextEditingController controller, String hint, IconData icon,
    Color onSurface, Color hintColor, Color fillColor, Color borderColor, {
    bool obscure = false, Widget? suffix, TextInputType? keyboardType,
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
        suffixIcon: suffix,
        filled: true,
        fillColor: fillColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: borderColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: borderColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent, width: 2)),
      ),
    );
  }

  Widget _eye(bool visible, VoidCallback onTap, Color color) => IconButton(
    icon: Icon(visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: color, size: 20),
    onPressed: onTap,
  );
}

// ─── Role data ─────────────────────────────────────────────────────────────────

class _RoleOption {
  final String value, label, emoji, description;
  const _RoleOption(this.value, this.label, this.emoji, this.description);
}
