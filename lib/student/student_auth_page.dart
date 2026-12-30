import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentAuthPage extends StatefulWidget {
  const StudentAuthPage({super.key});

  @override
  State<StudentAuthPage> createState() => _StudentAuthPageState();
}

class _StudentAuthPageState extends State<StudentAuthPage> {
  final _identity = TextEditingController();
  final _password = TextEditingController();
  bool _creating = false;
  bool _busy = false;
  bool _obscure = true;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _identity.dispose();
    _password.dispose();
    super.dispose();
  }

  String get _value => _identity.text.trim();

  bool get _isEmail => _value.contains('@');

  Future<void> _submit() async {
    final identity = _value;
    final password = _password.text;
    if (identity.isEmpty || password.isEmpty) {
      setState(() => _error = 'Renseigne ton identifiant et ton mot de passe.');
      return;
    }
    if (!_isEmail && !RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(identity)) {
      setState(() => _error = 'Entre un numéro au format international, par exemple +2376XXXXXXXX.');
      return;
    }
    setState(() { _busy = true; _error = null; _notice = null; });
    try {
      final auth = Supabase.instance.client.auth;
      if (_creating) {
        final response = _isEmail
            ? await auth.signUp(email: identity, password: password)
            : await auth.signUp(phone: identity, password: password);
        if (!mounted) return;
        if (response.session != null) {
          Navigator.of(context).pop(true);
        } else {
          setState(() => _notice = _isEmail
              ? 'Compte créé. Vérifie ton e-mail pour confirmer ton inscription, puis connecte-toi.'
              : 'Compte créé. Confirme le numéro avec le code SMS reçu, puis connecte-toi.');
          setState(() => _creating = false);
        }
      } else {
        if (_isEmail) {
          await auth.signInWithPassword(email: identity, password: password);
        } else {
          await auth.signInWithPassword(phone: identity, password: password);
        }
        if (!mounted) return;
        Navigator.of(context).pop(true);
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Connexion impossible. Vérifie la configuration Supabase et réessaie.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Espace élève')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.school_rounded, size: 64, color: Color(0xFF087A45)),
              const SizedBox(height: 18),
              Text(_creating ? 'Créer un compte élève' : 'Connexion élève',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('Utilise ton adresse e-mail ou ton numéro au format international.',
                textAlign: TextAlign.center),
              const SizedBox(height: 24),
              TextField(
                controller: _identity,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.username],
                decoration: const InputDecoration(
                  labelText: 'E-mail ou téléphone',
                  hintText: 'nom@email.com ou +2376XXXXXXXX',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _password,
                obscureText: _obscure,
                autofillHints: [ _creating ? AutofillHints.newPassword : AutofillHints.password ],
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              if (_notice != null) ...[
                const SizedBox(height: 12),
                Text(_notice!, style: const TextStyle(color: Color(0xFF087A45))),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_creating ? 'Créer mon compte' : 'Se connecter'),
                ),
              ),
              TextButton(
                onPressed: _busy ? null : () => setState(() {
                  _creating = !_creating; _error = null; _notice = null;
                }),
                child: Text(_creating ? 'J’ai déjà un compte' : 'Créer un compte élève'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
