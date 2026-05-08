import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/user_role.dart';
import '../session/session_controller.dart';

class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate>
    with TickerProviderStateMixin {
  late final TabController tabController;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final signupEmailController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final resetEmailController = TextEditingController();
  final otpEmailController = TextEditingController();
  final otpCodeController = TextEditingController();
  final totpNameController = TextEditingController();
  final totpFactorIdController = TextEditingController();
  final totpChallengeIdController = TextEditingController();
  final totpCodeController = TextEditingController();

  UserRole signupRole = UserRole.buyer;
  String signupLanguage = 'en';
  String signupCurrency = 'USD';
  bool rememberDevice = true;
  bool isBusy = false;
  String? message;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    emailController.dispose();
    passwordController.dispose();
    signupEmailController.dispose();
    signupPasswordController.dispose();
    resetEmailController.dispose();
    otpEmailController.dispose();
    otpCodeController.dispose();
    totpNameController.dispose();
    totpFactorIdController.dispose();
    totpChallengeIdController.dispose();
    totpCodeController.dispose();
    super.dispose();
  }

  Future<void> _runAction(Future<String?> Function() action) async {
    setState(() {
      isBusy = true;
      message = null;
    });

    try {
      final result = await action();
      if (!mounted) {
        return;
      }
      setState(() {
        message = result ?? 'Action completed successfully.';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        message = error.toString().replaceFirst('Exception: ', '').replaceFirst('StateError: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign in to ASTEAI'),
        bottom: TabBar(
          controller: tabController,
          tabs: const [
            Tab(text: 'Sign in'),
            Tab(text: 'Sign up'),
            Tab(text: 'OTP & MFA'),
            Tab(text: 'Reset password'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Authenticate with Supabase, then the app hydrates the profile row and routes you to the correct workspace.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          if (message != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(message!),
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            height: 740,
            child: TabBarView(
              controller: tabController,
              children: [
                _buildSignInTab(context),
                _buildSignUpTab(context),
                _buildOtpAndMfaTab(context),
                _buildResetTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildSignInTab(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Email and password'),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: rememberDevice,
            contentPadding: EdgeInsets.zero,
            onChanged: isBusy ? null : (value) => setState(() => rememberDevice = value ?? false),
            title: const Text('Remember this device'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: isBusy
                ? null
                : () => _runAction(() async {
                      await ref.read(sessionControllerProvider.notifier).signInWithEmailPassword(
                            email: emailController.text.trim(),
                            password: passwordController.text,
                          );
                      return 'Signed in with email and password.';
                    }),
            child: const Text('Sign in'),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('OAuth providers'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          await ref.read(sessionControllerProvider.notifier).signInWithOAuth(OAuthProvider.google);
                          return 'Google sign-in launched.';
                        }),
                child: const Text('Google'),
              ),
              OutlinedButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          await ref.read(sessionControllerProvider.notifier).signInWithOAuth(OAuthProvider.apple);
                          return 'Apple sign-in launched.';
                        }),
                child: const Text('Apple'),
              ),
              OutlinedButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          await ref.read(sessionControllerProvider.notifier).signInWithOAuth(OAuthProvider.github);
                          return 'GitHub sign-in launched.';
                        }),
                child: const Text('GitHub'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: isBusy
                ? null
                : () => _runAction(() async {
                      await ref.read(sessionControllerProvider.notifier).signInWithEmailOtp(
                            email: emailController.text.trim(),
                          );
                      return 'Magic link or email OTP sent to the address above.';
                    }),
            child: const Text('Send email OTP / magic link'),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpTab(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: signupEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: signupPasswordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<UserRole>(
            initialValue: signupRole,
            decoration: const InputDecoration(labelText: 'Role'),
            items: const [
              DropdownMenuItem(value: UserRole.buyer, child: Text('Buyer')),
              DropdownMenuItem(value: UserRole.expert, child: Text('Expert')),
            ],
            onChanged: isBusy ? null : (value) => setState(() => signupRole = value ?? UserRole.buyer),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: signupLanguage,
            decoration: const InputDecoration(labelText: 'Language'),
            items: const [
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'fr', child: Text('French')),
              DropdownMenuItem(value: 'es', child: Text('Spanish')),
            ],
            onChanged: isBusy ? null : (value) => setState(() => signupLanguage = value ?? 'en'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: signupCurrency,
            decoration: const InputDecoration(labelText: 'Currency'),
            items: const [
              DropdownMenuItem(value: 'USD', child: Text('USD')),
              DropdownMenuItem(value: 'EUR', child: Text('EUR')),
              DropdownMenuItem(value: 'GBP', child: Text('GBP')),
            ],
            onChanged: isBusy ? null : (value) => setState(() => signupCurrency = value ?? 'USD'),
          ),
          const SizedBox(height: 16),
          const Text(
            'Admin accounts are invite-only and should be assigned manually after signup.',
            style: TextStyle(color: Color(0xFF93A4BC)),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: isBusy
                ? null
                : () => _runAction(() async {
                      await ref.read(sessionControllerProvider.notifier).signUpWithEmailPassword(
                            email: signupEmailController.text.trim(),
                            password: signupPasswordController.text,
                            role: signupRole,
                            languageCode: signupLanguage,
                            currencyCode: signupCurrency,
                          );
                      return 'Account created. Complete any email confirmation that Supabase sends.';
                    }),
            child: const Text('Create account'),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpAndMfaTab(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Email OTP'),
          TextField(
            controller: otpEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: otpCodeController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'OTP or verification code'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          await ref.read(sessionControllerProvider.notifier).signInWithEmailOtp(
                                email: otpEmailController.text.trim(),
                              );
                          return 'OTP sent.';
                        }),
                child: const Text('Send code'),
              ),
              OutlinedButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          await ref.read(sessionControllerProvider.notifier).verifyEmailOtp(
                                email: otpEmailController.text.trim(),
                                token: otpCodeController.text.trim(),
                              );
                          return 'Email OTP verified.';
                        }),
                child: const Text('Verify code'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('TOTP MFA'),
          TextField(
            controller: totpNameController,
            decoration: const InputDecoration(labelText: 'Friendly name for this factor'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: totpFactorIdController,
            decoration: const InputDecoration(labelText: 'Factor ID'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: totpChallengeIdController,
            decoration: const InputDecoration(labelText: 'Challenge ID'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: totpCodeController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'TOTP code'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          return ref.read(sessionControllerProvider.notifier).enrollTotpFactor(
                                friendlyName: totpNameController.text.trim().isEmpty
                                    ? 'ASTEAI mobile'
                                    : totpNameController.text.trim(),
                              );
                        }),
                child: const Text('Enroll TOTP'),
              ),
              OutlinedButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          return ref.read(sessionControllerProvider.notifier).challengeTotpFactor(
                                factorId: totpFactorIdController.text.trim(),
                              );
                        }),
                child: const Text('Create challenge'),
              ),
              OutlinedButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          return ref.read(sessionControllerProvider.notifier).verifyTotpFactor(
                                factorId: totpFactorIdController.text.trim(),
                                challengeId: totpChallengeIdController.text.trim(),
                                code: totpCodeController.text.trim(),
                              );
                        }),
                child: const Text('Verify TOTP'),
              ),
              TextButton(
                onPressed: isBusy
                    ? null
                    : () => _runAction(() async {
                          return ref.read(sessionControllerProvider.notifier).currentAuthenticatorAssuranceLevel();
                        }),
                child: const Text('Check AAL'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResetTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: resetEmailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: isBusy
              ? null
              : () => _runAction(() async {
                    await ref.read(sessionControllerProvider.notifier).sendPasswordResetEmail(
                          email: resetEmailController.text.trim(),
                        );
                    return 'Password reset email sent.';
                  }),
          child: const Text('Send reset link'),
        ),
      ],
    );
  }
}
