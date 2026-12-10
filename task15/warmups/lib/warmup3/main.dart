// Warm-up 3 (20 min): a form with two fields. Controllers are created once
// in State and disposed; Form + GlobalKey<FormState> runs the validators.
// Run: flutter run -t lib/warmup3/main.dart
import 'package:flutter/material.dart';

import 'validators.dart';

void main() => runApp(const MaterialApp(home: SignUpForm()));

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _key = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_key.currentState?.validate() ?? false)) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Welcome, ${_email.text}')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sign up')),
    body: Form(
      key: _key,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: validateEmail,
          ),
          TextFormField(
            controller: _password,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            validator: validatePassword,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('Create account')),
        ],
      ),
    ),
  );
}
