import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/busy_button.dart';
import '../../../core/ui/describe_error.dart';
import '../../../core/ui/routes.dart';
import '../state/auth_notifier.dart';

/// Screen 1 — sign in against dummyjson.com/auth/login (a real JWT).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_form.currentState?.validate() != true) return;
    final ok = await context
        .read<AuthNotifier>()
        .signIn(_username.text, _password.text);
    if (ok && mounted) {
      unawaited(Navigator.pushReplacementNamed(context, Routes.catalogue));
    }
  }

  /// "Session expired" after a 401 (F3), or the server's own error text.
  List<Widget> _messages(AuthNotifier auth) {
    final error = auth.error;
    final style = TextStyle(color: Theme.of(context).colorScheme.error);
    return [
      if (auth.expired && error == null)
        Text('Your session has expired. Please sign in again.', style: style),
      // the server's own message, e.g. "Invalid credentials"
      if (error != null) Text(describeError(error), style: style),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(children: [
              Icon(Icons.favorite,
                  size: 56, color: Theme.of(context).colorScheme.primary),
              Text('Wishly', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 24),
              TextFormField(
                controller: _username,
                decoration: const InputDecoration(
                    labelText: 'Username', helperText: 'Demo account: emilys'),
                textInputAction: TextInputAction.next,
                autocorrect: false,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                validator: (v) => (v ?? '').trim().length >= 3
                    ? null
                    : 'At least 3 characters',
              ),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Password',
                    helperText: 'Demo password: emilyspass'),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                validator: (v) =>
                    (v ?? '').length >= 6 ? null : 'At least 6 characters',
              ),
              const SizedBox(height: 16),
              ..._messages(auth),
              const SizedBox(height: 8),
              BusyButton(
                busy: auth.busy,
                onPressed: _submit,
                label: 'Sign in',
                icon: Icons.login,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
