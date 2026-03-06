import 'dart:developer' as developer;

/// 📧 Email Service — Welcome email for new AAKAR users
///
/// Currently logs the full HTML email to the debug console.
/// Wire to a real SMTP or Firebase Cloud Function for production use.
class EmailService {
  /// Sends a welcome email asynchronously after successful registration.
  /// Failures are caught silently and logged. Does not block navigation.
  static Future<void> sendWelcomeEmail({
    required String email,
    required String fullName,
    required String role,
  }) async {
    try {
      final roleLabel = _getRoleLabel(role);
      final htmlBody = _buildEmailHtml(fullName: fullName, role: roleLabel);

      // Log to debug console (replace with real SMTP/Firebase call in production)
      developer.log(
        '📧 Welcome Email ─────────────────────────────────\n'
        'To: $email\n'
        'Subject: Welcome to AAKAR – Supporting Emotional Growth Together\n'
        'Body:\n$htmlBody\n'
        '─────────────────────────────────────────────────',
        name: 'EmailService',
      );

      // TODO: Replace with real email sending, e.g.:
      // await http.post(
      //   Uri.parse('https://your-backend/send-email'),
      //   body: json.encode({
      //     'to': email,
      //     'subject': 'Welcome to AAKAR',
      //     'html': htmlBody,
      //   }),
      // );
    } catch (e) {
      developer.log('EmailService error: $e', name: 'EmailService');
    }
  }

  static String _getRoleLabel(String role) {
    switch (role) {
      case 'child':
        return 'Child';
      case 'parent':
        return 'Parent';
      case 'teacher':
        return 'Teacher';
      case 'therapist':
        return 'Therapist';
      default:
        return role;
    }
  }

  static String _buildEmailHtml({
    required String fullName,
    required String role,
  }) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <style>
    body { font-family: Arial, sans-serif; color: #333; background: #f8f8f8; }
    .container { max-width: 600px; margin: 40px auto; background: white; border-radius: 16px; padding: 40px; box-shadow: 0 4px 20px rgba(0,0,0,0.08); }
    .logo { text-align: center; margin-bottom: 32px; }
    .logo h1 { color: #7C4DFF; font-size: 28px; letter-spacing: 6px; }
    h2 { color: #333; font-size: 22px; }
    .role-badge { display: inline-block; background: #EDE7F6; color: #7C4DFF; padding: 6px 16px; border-radius: 20px; font-weight: bold; margin: 8px 0; }
    .features { background: #f4f2ff; border-radius: 12px; padding: 20px; margin: 20px 0; }
    .features ul { margin: 0; padding-left: 20px; }
    .features li { margin-bottom: 8px; color: #444; }
    .footer { text-align: center; color: #999; font-size: 12px; margin-top: 32px; }
    .divider { border: none; border-top: 1px solid #eee; margin: 24px 0; }
  </style>
</head>
<body>
  <div class="container">
    <div class="logo">
      <h1>A.A.K.A.R</h1>
      <p style="color:#999; font-size:13px;">AI Assistive Kit for Autism &amp; Research</p>
    </div>
    <h2>Dear $fullName,</h2>
    <p>Welcome to <strong>AAKAR</strong>.</p>
    <p>We are glad to have you as part of a platform dedicated to helping children understand and express their emotions better.</p>
    <p>Your account has been successfully created with the role of:</p>
    <div class="role-badge">$role</div>
    <div class="features">
      <p><strong>With AAKAR, you can:</strong></p>
      <ul>
        <li>Monitor emotional development</li>
        <li>Support structured learning</li>
        <li>Collaborate with professionals</li>
        <li>Build a nurturing environment for children</li>
      </ul>
    </div>
    <hr class="divider">
    <p style="color:#e53935; font-size:13px;">If you did not create this account, please contact our support team immediately.</p>
    <p>Thank you for being part of this journey toward emotional growth.</p>
    <p>Warm regards,<br><strong>Team AAKAR</strong></p>
    <div class="footer">
      <p>&copy; ${DateTime.now().year} AAKAR — AI Assistive Kit for Autism &amp; Research</p>
    </div>
  </div>
</body>
</html>
''';
  }
}
