import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _urlController = TextEditingController(text: settings.deepFaceApiUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // ── 🌗 Appearance ─────────────────────────────────────────────────
          _sectionHeader('🎨  Appearance'),
          const SizedBox(height: 8),
          _SettingCard(
            child: SwitchListTile(
              title: Text('Dark Mode',
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface)),
              subtitle: Text(
                settings.isDarkMode
                    ? 'Currently using dark theme'
                    : 'Currently using light theme',
                style: GoogleFonts.inter(fontSize: 13),
              ),
              value: settings.isDarkMode,
              onChanged: (_) => settings.toggleTheme(),
              secondary: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  settings.isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  key: ValueKey(settings.isDarkMode),
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── 🔊 Audio & Accessibility ──────────────────────────────────────
          _sectionHeader('🔊  Audio & Voice'),
          const SizedBox(height: 8),
          _SettingCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Sound Effects',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface)),
                  subtitle: Text('Play sounds on button taps',
                      style: GoogleFonts.inter(fontSize: 13)),
                  value: settings.soundEffectsEnabled,
                  onChanged: (_) => settings.toggleSoundEffects(),
                  secondary: const Icon(Icons.volume_up_rounded,
                      color: AppColors.primary),
                ),
                const Divider(height: 0, indent: 16, endIndent: 16),
                SwitchListTile(
                  title: Text('Text-to-Speech',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface)),
                  subtitle: Text('Read results aloud',
                      style: GoogleFonts.inter(fontSize: 13)),
                  value: settings.ttsEnabled,
                  onChanged: (_) => settings.toggleTTS(),
                  secondary: const Icon(Icons.record_voice_over_rounded,
                      color: AppColors.primary),
                ),
                const Divider(height: 0, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.speed_rounded,
                      color: AppColors.primary),
                  title: Text('TTS Speed',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Slider(
                        value: settings.ttsSpeed,
                        min: 0.5,
                        max: 2.0,
                        divisions: 6,
                        label: '${settings.ttsSpeed.toStringAsFixed(1)}x',
                        activeColor: AppColors.primary,
                        onChanged: (v) => settings.setTTSSpeed(v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── ♿ Accessibility ───────────────────────────────────────────────
          _sectionHeader('♿  Accessibility'),
          const SizedBox(height: 8),
          _SettingCard(
            child: SwitchListTile(
              title: Text('Color Blind Mode',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface)),
              subtitle: Text('Adjust colors for better visibility',
                  style: GoogleFonts.inter(fontSize: 13)),
              value: settings.colorBlindMode,
              onChanged: (_) => settings.toggleColorBlindMode(),
              secondary: const Icon(Icons.palette_outlined,
                  color: AppColors.primary),
            ),
          ),

          const SizedBox(height: 24),

          // ── 🤖 AI Backend ──────────────────────────────────────────────────
          _sectionHeader('🤖  AI Backend'),
          const SizedBox(height: 8),
          _SettingCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Use DeepFace Cloud AI',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface)),
                  subtitle: Text(
                    settings.useDeepFaceBackend
                        ? '🌐 Sending to backend server (more accurate)'
                        : '📱 Running on-device TFLite model (offline)',
                    style: GoogleFonts.inter(fontSize: 12),
                  ),
                  value: settings.useDeepFaceBackend,
                  onChanged: (_) => settings.toggleDeepFaceBackend(),
                  secondary: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      settings.useDeepFaceBackend
                          ? Icons.cloud_rounded
                          : Icons.phone_android_rounded,
                      key: ValueKey(settings.useDeepFaceBackend),
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                ),
                if (settings.useDeepFaceBackend) ...[
                  const Divider(height: 0, indent: 16, endIndent: 16),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('API URL (EC2 or local)',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600, fontSize: 13,
                                color: Theme.of(context).colorScheme.onSurface)),
                        const SizedBox(height: 6),
                        Row(children: [
                          Expanded(
                            child: TextField(
                              controller: _urlController,
                              style: GoogleFonts.inter(fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'http://YOUR_EC2_IP:8000',
                                hintStyle: GoogleFonts.inter(fontSize: 12),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                      color: AppColors.primary, width: 2),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () {
                              settings.setDeepFaceApiUrl(_urlController.text);
                              FocusScope.of(context).unfocus();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('API URL saved ✓'),
                                  behavior: SnackBarBehavior.floating,
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                            ),
                            child: const Icon(Icons.check_rounded, size: 18),
                          ),
                        ]),
                        const SizedBox(height: 6),
                        Text(
                          'Current: ${settings.deepFaceApiUrl}',
                          style: GoogleFonts.inter(
                              fontSize: 11,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── ℹ️ About ──────────────────────────────────────────────────────
          _sectionHeader('ℹ️  About'),
          const SizedBox(height: 8),
          _SettingCard(
            child: Column(
              children: [
                ListTile(
                  leading:
                      const Icon(Icons.info_outline, color: AppColors.primary),
                  title: Text('About A.A.K.A.R',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface)),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textMuted),
                  onTap: () => Navigator.pushNamed(context, '/about'),
                ),
                const Divider(height: 0, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.app_settings_alt_rounded,
                      color: AppColors.primary),
                  title: Text('Version',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface)),
                  trailing: Text('1.0.0',
                      style: GoogleFonts.inter(
                          color: AppColors.textSecondary, fontSize: 13)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Logout ────────────────────────────────────────────────────────
          _SettingCard(
            child: ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              title: Text('Logout',
                  style: GoogleFonts.inter(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w700,
                  )),
              onTap: () {
                context.read<AuthProvider>().logout();
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (r) => false);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 0),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textMuted,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ─── Card wrapper ──────────────────────────────────────────────────────────────

class _SettingCard extends StatelessWidget {
  final Widget child;
  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ??
            Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder, width: 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
