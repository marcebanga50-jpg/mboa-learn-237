import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'catalog_admin_page.dart';
import 'mboa_auth_service.dart';

const _adminGreen = Color(0xFF087A45);
const _adminInk = Color(0xFF17324D);

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});
  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  bool _resetLoading = false;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    if (MboaSupabaseConfig.isConfigured) {
      _authSubscription = MboaAuthService.instance.client.auth.onAuthStateChange.listen((state) {
        if (state.event == AuthChangeEvent.passwordRecovery && mounted) {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminPasswordResetPage()));
        }
      });
    }
  }

  @override
  void dispose() {
    if (MboaSupabaseConfig.isConfigured) _authSubscription.cancel();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!MboaSupabaseConfig.isConfigured) return;
    setState(() => _loading = true);
    try {
      await MboaAuthService.instance.signIn(_email.text, _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CatalogAdminPage()),
      );
    } on AuthException catch (e) {
      _message(_friendlyAuthError(e.message));
    } on MboaAdminAccessException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('Connexion impossible. Vérifie ta connexion Internet et réessaie.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendReset() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      _message('Saisis d’abord ton adresse e-mail.');
      return;
    }
    setState(() => _resetLoading = true);
    try {
      await MboaAuthService.instance.sendPasswordReset(email);
      _message('Si ce compte existe, un lien de réinitialisation vient d’être envoyé.');
    } on AuthException catch (e) {
      _message(_friendlyAuthError(e.message));
    } catch (_) {
      _message('Impossible d’envoyer le lien. Réessaie plus tard.');
    } finally {
      if (mounted) setState(() => _resetLoading = false);
    }
  }

  String _friendlyAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('failed host lookup') ||
        lower.contains('socketexception') ||
        lower.contains('no address associated with hostname') ||
        lower.contains('network is unreachable')) {
      return 'Serveur inaccessible : vérifie Internet, désactive temporairement le VPN ou le DNS privé, puis réessaie.';
    }
    return message;
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Administration MBOA LEARN 237')),
    body: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(padding: const EdgeInsets.all(24), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.admin_panel_settings_outlined, size: 54, color: _adminGreen),
            const SizedBox(height: 14),
            const Text('Connexion administrateur', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: _adminInk)),
            const SizedBox(height: 8),
            const Text('Accès réservé aux comptes auxquels le rôle platform_admin a été attribué côté serveur.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, height: 1.4)),
            const SizedBox(height: 22),
            if (!MboaSupabaseConfig.isConfigured)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFFFF4DE), borderRadius: BorderRadius.circular(12)),
                child: const Text('Le backend Supabase est créé. Pour activer la connexion, lance l’application avec l’URL du projet et sa clé publishable dans les paramètres de compilation.',
                  style: TextStyle(fontSize: 13, height: 1.4)),
              ),
            const SizedBox(height: 16),
            TextField(controller: _email, keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.username, AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Adresse e-mail', prefixIcon: Icon(Icons.email_outlined), border: OutlineInputBorder())),
            const SizedBox(height: 14),
            TextField(controller: _password, obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(labelText: 'Mot de passe', prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off)),
                border: const OutlineInputBorder()),
              onSubmitted: (_) => _login()),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _loading || !MboaSupabaseConfig.isConfigured ? null : _login,
              icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.login),
              label: Text(_loading ? 'Connexion…' : 'Se connecter'),
              style: FilledButton.styleFrom(backgroundColor: _adminGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
            ),
            TextButton(
              onPressed: _resetLoading || !MboaSupabaseConfig.isConfigured ? null : _sendReset,
              child: Text(_resetLoading ? 'Envoi du lien…' : 'Mot de passe oublié ?'),
            ),
            const SizedBox(height: 12),
            const Text('Aucune création de compte public. Les comptes administrateurs seront provisionnés de manière contrôlée.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.black45)),
          ],
        )),
      )),
    )),
  );
}

class AdminPasswordResetPage extends StatefulWidget {
  const AdminPasswordResetPage({super.key});
  @override
  State<AdminPasswordResetPage> createState() => _AdminPasswordResetPageState();
}

class _AdminPasswordResetPageState extends State<AdminPasswordResetPage> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_password.text.length < 8) {
      _message('Le mot de passe doit contenir au moins 8 caractères.');
      return;
    }
    if (_password.text != _confirm.text) {
      _message('Les deux mots de passe ne correspondent pas.');
      return;
    }
    setState(() => _loading = true);
    try {
      await MboaAuthService.instance.updatePassword(_password.text);
      if (!mounted) return;
      _message('Mot de passe modifié. Connecte-toi avec ton nouveau mot de passe.');
      await MboaAuthService.instance.signOut();
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('La modification a échoué. Ouvre à nouveau le lien reçu par e-mail.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Réinitialiser le mot de passe')),
    body: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.lock_reset_rounded, size: 58, color: _adminGreen),
          const SizedBox(height: 16),
          const Text('Choisis ton nouveau mot de passe', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _adminInk)),
          const SizedBox(height: 22),
          TextField(controller: _password, obscureText: _obscure,
            decoration: InputDecoration(labelText: 'Nouveau mot de passe',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off)))),
          const SizedBox(height: 14),
          TextField(controller: _confirm, obscureText: _obscure,
            decoration: const InputDecoration(labelText: 'Confirmer le mot de passe',
              border: OutlineInputBorder())),
          const SizedBox(height: 20),
          FilledButton(onPressed: _loading ? null : _save,
            style: FilledButton.styleFrom(backgroundColor: _adminGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
            child: Text(_loading ? 'Enregistrement…' : 'Enregistrer le nouveau mot de passe')),
        ]),
      ),
    )),
  );
}
