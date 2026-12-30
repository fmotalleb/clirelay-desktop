import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/failure.dart';
import '../../../core/network/relay.dart';
import 'auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  final url = TextEditingController(),
      username = TextEditingController(),
      password = TextEditingController();
  bool visible = false, remember = true;
  @override
  void dispose() {
    url.dispose();
    username.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) {
      return;
    }
    final base = normalize(url.text);
    if (base.startsWith('http:') &&
        !await confirm(
          context,
          'Unencrypted connection',
          'HTTP exposes your password, tokens and key to anyone who can intercept traffic. Use HTTPS whenever possible.',
          action: 'Use HTTP',
        )) {
      return;
    }
    if (!mounted) {
      return;
    }
    context.read<AuthBloc>().add(
      Login(base, username.text.trim(), password.text, remember),
    );
    password.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final busy = state.phase == AuthPhase.authenticating;
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 434),
            child: Form(
              key: form,
              child: Panel([
                Row(
                  children: [
                    Image.asset('assets/app.png', width: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'CLIRelay Companion',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Text('Sign in with your CLIRelay portal account.'),
                TextFormField(
                  controller: url,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Portal URL',
                    hintText: 'https://relay.example.com',
                    prefixIcon: Icon(Icons.dns_outlined),
                  ),
                  validator: (s) {
                    try {
                      normalize(s!);
                      return null;
                    } catch (_) {
                      return Problem.url.message;
                    }
                  },
                ),
                TextFormField(
                  controller: username,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (s) =>
                      s!.trim().isEmpty ? 'Enter your username' : null,
                ),
                TextFormField(
                  controller: password,
                  obscureText: !visible,
                  enableSuggestions: false,
                  autocorrect: false,
                  onFieldSubmitted: busy ? null : (_) => submit(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: visible ? 'Hide password' : 'Show password',
                      onPressed: () => setState(() => visible = !visible),
                      icon: Icon(
                        visible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  validator: (s) => s!.isEmpty ? 'Enter your password' : null,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: remember,
                  onChanged: busy ? null : (v) => setState(() => remember = v!),
                  title: const Text('Save session in system keyring'),
                  subtitle: remember ? null : const Text('Session-only mode'),
                ),
                if (state.error case final error?) Notice(error.toString()),
                if (state.error?.problem == Problem.storage)
                  TextButton(
                    onPressed: () =>
                        context.read<AuthBloc>().add(const Logout()),
                    child: const Text('Retry removing saved session'),
                  ),
                if (state.error?.problem == Problem.password)
                  TextButton(
                    onPressed: () {
                      try {
                        launchUrl(
                          Uri.parse(
                            '${normalize(url.text)}/manage/apikey-lookup',
                          ),
                        );
                      } catch (_) {
                        form.currentState!.validate();
                      }
                    },
                    child: const Text('Open portal'),
                  ),
                if (busy) const LinearProgressIndicator(),
                FilledButton(
                  onPressed: busy ? null : submit,
                  child: Text(busy ? 'Signing in…' : 'Sign in'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
