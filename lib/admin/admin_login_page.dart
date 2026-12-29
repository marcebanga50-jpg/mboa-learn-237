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

  @override
  void dispose() {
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
      _message(e.message);
    } on MboaAdminAccessException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('Connexion impossible. Vérifie ta connexion Internet et réessaie.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                child: const Text('Le backend MBOA LEARN 237 n’est pas encore configuré. Cette connexion sera activée après la création du projet Supabase indépendant et l’ajout de ses paramètres publics.',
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
            const SizedBox(height: 12),
            const Text('Aucune création de compte public. Les comptes administrateurs seront provisionnés de manière contrôlée.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.black45)),
          ],
        )),
      )),
    )),
  );
}
