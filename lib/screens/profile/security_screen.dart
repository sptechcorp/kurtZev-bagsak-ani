import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/forgot_password_screen.dart';
import '../auth/logout_confirmation_screen.dart';
import '../../services/api_service.dart';
import '../../services/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/password_rules.dart';
import '../../widgets/password_requirements.dart';
import '../../widgets/app_snackbar.dart';

import 'package:bagsak_ani/theme/app_tokens.dart';
import 'package:bagsak_ani/localization/l10n.dart';
import '../../widgets/app_back_button.dart';
/// Settings -> Security. Supabase owns the password, password reset and
/// email verification; this screen only calls [AuthProvider], which keeps
/// that logic in one place. Only controls that work for the signed-in
/// account are shown. Staff (and other accounts whose password the server
/// checks itself, [SecurityStatus.serverPasswordSignIn]) can change their
/// password here too.
///
/// Not offered (see the project notes): signing out of all devices (Django
/// session tokens cannot be revoked yet). Deleting the account is under
/// Settings -> Account & data.
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _refreshing = false;
  bool _sendingVerification = false;

  @override
  void initState() {
    super.initState();
    // Show the account's real state, not a cached one.
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh(quiet: true));
  }

  bool get _busy => _refreshing || _sendingVerification;

  void _toast(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showAppSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : AppColors.primaryGreen,
      ),
    );
  }

  static String messageFor(Object e) {
    if (e is NetworkException) return l10n.unableToConnectPleaseCheckYour2;
    if (e is ApiException) {
      if (e.statusCode == 429) return l10n.tooManyAttemptsPleaseWaitA2;
      return e.message;
    }
    return l10n.somethingWentWrongPleaseTryAgain;
  }

  Future<void> _refresh({bool quiet = false}) async {
    if (_busy) return;
    setState(() => _refreshing = true);
    try {
      final status = await context.read<AuthProvider>().refreshSecurityStatus();
      if (!mounted || quiet) return;
      _toast(status.emailVerified ? l10n.yourEmailIsVerified : l10n.yourEmailIsNotVerifiedYet2);
    } catch (e) {
      if (mounted && !quiet) _toast(messageFor(e), error: true);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _resendVerification() async {
    if (_busy) return;
    setState(() => _sendingVerification = true);
    try {
      await context.read<AuthProvider>().resendVerificationEmail();
      if (mounted) _toast(l10n.verificationEmailSentCheckYourInbox);
    } catch (e) {
      if (mounted) _toast(messageFor(e), error: true);
    } finally {
      if (mounted) setState(() => _sendingVerification = false);
    }
  }

  /// The same emailed link as "Forgot password?" on the login screen.
  Future<void> _resetPassword(String email) async {
    if (_busy) return;
    await Navigator.of(context).push<String>(ForgotPasswordScreen.route(initialEmail: email));
  }

  Future<void> _changePassword({bool setOnly = false}) async {
    if (_busy) return;
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ChangePasswordDialog(setOnly: setOnly),
    );
    if (changed == true && mounted) _toast(l10n.yourPasswordHasBeenChangedSuccessfully);
  }

  void _signOut() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LogoutConfirmationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthProvider>().securityStatus;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                // HEADER
                Container(
                  color: AppColors.surface,
                  padding: const EdgeInsets.fromLTRB(AppSpace.xs, AppSpace.sm, AppSpace.lg, AppSpace.sm),
                  child: Row(
                    children: [
                      const AppBackButton(),
                      const SizedBox(width: AppSpace.xxs),
                      Expanded(
                        child: Text(
                          l10n.security,
                          style: context.text.titleLarge!.copyWith(color: AppColors.primaryGreen),
                        ),
                      ),
                      if (status.authSession)
                        IconButton(
                          key: const Key('security_refresh'),
                          onPressed: _busy ? null : _refresh,
                          icon: _refreshing
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : Icon(Icons.refresh_rounded, color: AppColors.primaryGreen),
                          tooltip: l10n.refreshStatus,
                        ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(l10n.securityStatus),
                        _statusRow(Icons.alternate_email, l10n.email, status.email ?? l10n.notAvailable),
                        _statusRow(
                          status.emailVerified ? Icons.verified_outlined : Icons.error_outline,
                          l10n.emailVerification,
                          status.emailVerified ? l10n.verified : l10n.notVerified,
                          highlight: !status.emailVerified,
                        ),
                        _statusRow(
                          Icons.password_rounded,
                          l10n.password,
                          status.passwordSignIn || status.serverPasswordSignIn ? l10n.available : l10n.notApplicable,
                        ),
                        _statusRow(
                          Icons.login_rounded,
                          l10n.signInMethod,
                          status.passwordSignIn || status.serverPasswordSignIn
                              ? l10n.emailPassword
                              : status.googleSignIn
                                  ? 'Google'
                                  : l10n.bagsakaniAccount,
                        ),

                        if (!status.authSession && !status.serverPasswordSignIn) ...[
                          const SizedBox(height: AppSpace.md),
                          _note(
                            l10n.toChangeYourPasswordOrManage,
                          ),
                        ],

                        if (status.authSession && !status.emailVerified) ...[
                          const SizedBox(height: AppSpace.xl),
                          _sectionTitle(l10n.emailVerification),
                          _note(l10n.pleaseVerifyYourEmailBeforeContinuing),
                          const SizedBox(height: AppSpace.sm),
                          _actionItem(
                            key: const Key('security_resend_verification'),
                            icon: Icons.mark_email_unread_outlined,
                            title: l10n.resendVerificationEmail,
                            busy: _sendingVerification,
                            onTap: _resendVerification,
                          ),
                          _actionItem(
                            key: const Key('security_check_verification'),
                            icon: Icons.verified_outlined,
                            title: l10n.checkVerification,
                            busy: _refreshing,
                            onTap: _refresh,
                          ),
                        ],

                        if (status.passwordSignIn) ...[
                          const SizedBox(height: AppSpace.xl),
                          _sectionTitle(l10n.password),
                          _actionItem(
                            key: const Key('security_change_password'),
                            icon: Icons.lock_outline,
                            title: l10n.changePassword,
                            onTap: _changePassword,
                          ),
                          _actionItem(
                            key: const Key('security_reset_password'),
                            icon: Icons.lock_reset_rounded,
                            title: l10n.resetPasswordByEmail,
                            onTap: () => _resetPassword(status.email!),
                          ),
                        ],

                        // Signed in with Google only: a password can be added,
                        // so the same account also logs in with email.
                        if (status.authSession && !status.passwordSignIn && status.email != null) ...[
                          const SizedBox(height: AppSpace.xl),
                          _sectionTitle(l10n.password),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.xs),
                            child: Text(
                              l10n.setPasswordGoogleHint,
                              style: TextStyle(color: AppColors.secondaryText, fontSize: AppTextSize.body),
                            ),
                          ),
                          _actionItem(
                            key: const Key('security_set_password'),
                            icon: Icons.lock_outline,
                            title: l10n.setAPassword,
                            onTap: () => _changePassword(setOnly: true),
                          ),
                        ],

                        if (status.serverPasswordSignIn) ...[
                          const SizedBox(height: AppSpace.xl),
                          _sectionTitle(l10n.password),
                          _actionItem(
                            key: const Key('security_change_password'),
                            icon: Icons.lock_outline,
                            title: l10n.changePassword,
                            onTap: _changePassword,
                          ),
                        ],

                        const SizedBox(height: AppSpace.xl),
                        _sectionTitle(l10n.session),
                        _actionItem(
                          key: const Key('security_sign_out'),
                          icon: Icons.logout,
                          title: l10n.signOut,
                          onTap: _signOut,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.sm),
      child: Text(
        title,
        style: TextStyle(color: AppColors.secondaryText, fontSize: AppTextSize.body, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _note(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
      child: Text(text, style: TextStyle(color: AppColors.secondaryText, fontSize: AppTextSize.body, height: 1.4)),
    );
  }

  Widget _statusRow(IconData icon, String label, String value, {bool highlight = false}) {
    return Container(
      color: AppColors.surface,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(
          children: [
            Icon(icon, color: highlight ? AppColors.error : AppColors.primaryGreen, size: 24),
            const SizedBox(width: AppSpace.lg),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: AppColors.primaryText, fontSize: AppTextSize.bodyLarge, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: highlight ? AppColors.error : AppColors.secondaryText,
                  fontSize: AppTextSize.body,
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionItem({
    required Key key,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool busy = false,
  }) {
    return Material(
      key: key,
      color: AppColors.surface,
      child: InkWell(
        onTap: _busy ? null : onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primaryGreen, size: 24),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: AppColors.primaryText, fontSize: AppTextSize.bodyLarge, fontWeight: FontWeight.w500),
                ),
              ),
              busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(Icons.chevron_right, color: AppColors.primaryGreen, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Current password, new password, confirm. Pops `true` once the password
/// was changed (Supabase, or the server for staff accounts). The fields are
/// cleared and disposed on close; no password leaves this dialog except
/// through [AuthProvider.changePassword].
class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key, this.setOnly = false});

  /// Google-only account adding a password: no current password to prove,
  /// the Google sign-in already did.
  final bool setOnly;

  /// The shared sign-up rules ([PasswordRules]), plus: not the current one.
  static String? newPasswordProblem(String value, {String current = '', String? email}) {
    final problem = PasswordRules.validate(value, email: email);
    if (problem != null) return problem;
    if (current.isNotEmpty && value == current) return l10n.chooseAPasswordDifferentFromThe;
    return null;
  }

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  bool _obscure = true;
  String? _error;

  /// For the "does not contain your email name" rule.
  String? _email;

  @override
  void initState() {
    super.initState();
    _email = context.read<AuthProvider>().securityStatus.email;
  }

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _clear() {
    _current.clear();
    _newPassword.clear();
    _confirm.clear();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      final auth = context.read<AuthProvider>();
      if (widget.setOnly) {
        await auth.setPassword(_newPassword.text);
      } else {
        await auth.changePassword(
          currentPassword: _current.text,
          newPassword: _newPassword.text,
        );
      }
      _clear();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _SecurityScreenState.messageFor(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          tooltip: _obscure ? l10n.showPasswords : l10n.hidePasswords,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.setOnly ? l10n.setAPassword : l10n.changePassword),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!widget.setOnly) TextFormField(
                key: const Key('current_password_field'),
                controller: _current,
                obscureText: _obscure,
                enabled: !_saving,
                autofillHints: const [AutofillHints.password],
                decoration: _decoration(l10n.currentPassword),
                validator: (v) => (v == null || v.isEmpty) ? l10n.pleaseEnterYourCurrentPassword : null,
              ),
              const SizedBox(height: AppSpace.md),
              TextFormField(
                key: const Key('new_password_field'),
                controller: _newPassword,
                obscureText: _obscure,
                enabled: !_saving,
                autofillHints: const [AutofillHints.newPassword],
                decoration: _decoration(l10n.newPassword2),
                validator: (v) =>
                    ChangePasswordDialog.newPasswordProblem(v ?? '', current: _current.text, email: _email),
              ),
              PasswordRequirements(password: _newPassword, email: _email),
              const SizedBox(height: AppSpace.md),
              TextFormField(
                key: const Key('confirm_password_field'),
                controller: _confirm,
                obscureText: _obscure,
                enabled: !_saving,
                decoration: _decoration(l10n.confirmNewPassword2),
                validator: (v) => PasswordRules.validateConfirmation(v, _newPassword.text),
                onFieldSubmitted: (_) => _submit(),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpace.md),
                Text(
                  _error!,
                  key: const Key('change_password_error'),
                  style: TextStyle(color: AppColors.error, fontSize: AppTextSize.body),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () {
                  _clear();
                  Navigator.pop(context, false);
                },
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          key: const Key('change_password_submit'),
          onPressed: _saving ? null : _submit,
          child: _saving
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.onPrimary),
                )
              : Text(widget.setOnly ? l10n.setAPassword : l10n.changePassword),
        ),
      ],
    );
  }
}
