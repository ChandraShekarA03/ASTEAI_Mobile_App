import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../session/session_controller.dart';

class AuthCallbackPage extends ConsumerStatefulWidget {
  const AuthCallbackPage({super.key});

  @override
  ConsumerState<AuthCallbackPage> createState() => _AuthCallbackPageState();
}

class _AuthCallbackPageState extends ConsumerState<AuthCallbackPage> {
  String status = 'Completing sign-in...';
  bool isBusy = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _completeCallback();
    });
  }

  Future<void> _completeCallback() async {
    try {
      await Supabase.instance.client.auth.getSessionFromUrl(Uri.base);
      if (!mounted) {
        return;
      }
      setState(() {
        status = 'Authentication completed. You can return to the app.';
        isBusy = false;
      });
      ref.invalidate(sessionControllerProvider);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        status = error.toString().replaceFirst('Exception: ', '');
        isBusy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auth callback')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isBusy) const CircularProgressIndicator(),
              if (isBusy) const SizedBox(height: 20),
              Text(
                status,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
