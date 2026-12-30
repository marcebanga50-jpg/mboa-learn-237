import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'student_optional_language_page.dart';
import 'student_dashboard_page.dart';

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  final _name = TextEditingController();
  List<Map<String, dynamic>> _pathways = [];
  String? _pathwayId;
  String _interfaceLanguage = 'fr';
  bool _loading = true;
  bool _saving = false;
  String? _error;

  SupabaseClient get _client => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String _label(Map<String, dynamic> p) {
    final parts = [
      p['subsystem'] == 'anglophone' ? 'Anglophone' : 'Francophone',
      p['education_order'] == 'secondary_technical' ? 'Technique' : 'Général',
      p['class_name']?.toString() ?? '',
      p['stream_group']?.toString() ?? '',
      p['stream_code']?.toString() ?? '',
      p['specialty_name']?.toString() ?? '',
    ].where((s) => s.trim().isNotEmpty).toList();
    return parts.join(' • ');
  }

  Future<void> _load() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('Session élève introuvable.');
      final profile = await _client.from('student_profiles')
          .select('full_name,pathway_id,interface_language')
          .eq('user_id', user.id).maybeSingle();
      if (profile != null) {
        _name.text = (profile['full_name'] ?? '').toString();
        _pathwayId = profile['pathway_id']?.toString();
        _interfaceLanguage = (profile['interface_language'] ?? 'fr').toString();
      }
      if (profile != null && (profile['pathway_id']?.toString().isNotEmpty ?? false)) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => StudentOptionalLanguagePage(pathwayId: profile['pathway_id'].toString())));
        return;
      }
      final rows = await _client.from('curriculum_pathways')
          .select('id,subsystem,education_order,class_name,stream_group,stream_code,specialty_name,verification_status')
          .inFilter('verification_status', ['needs_review','verified','approved'])
          .order('subsystem').order('education_order').order('level_position');
      if (!mounted) return;
      setState(() {
        _pathways = (rows as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
        if (_pathwayId != null && !_pathways.any((p) => p['id'].toString() == _pathwayId)) {
          _pathwayId = null;
        }
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = 'Impossible de charger ton profil ou le catalogue : $e'; _loading = false; });
    }
  }

  Future<void> _save() async {
    final user = _client.auth.currentUser;
    final name = _name.text.trim();
    if (user == null) return;
    if (name.length < 2 || _pathwayId == null) {
      setState(() => _error = 'Indique ton nom complet et sélectionne ton parcours scolaire.');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      await _client.from('student_profiles').upsert({
        'user_id': user.id,
        'full_name': name,
        'pathway_id': _pathwayId,
        'interface_language': _interfaceLanguage,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil élève enregistré.')),
      );
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => StudentOptionalLanguagePage(pathwayId: _pathwayId!),
      ));
    } on PostgrestException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Enregistrement impossible. Réessaie.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _signOut() async {
    await _client.auth.signOut();
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil de l’élève'),
        actions: [IconButton(tooltip: 'Déconnexion', onPressed: _signOut, icon: const Icon(Icons.logout))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text('Ton parcours scolaire', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Color(0xFF17324D))),
          const SizedBox(height: 8),
          const Text('Renseigne ton nom et sélectionne exactement ton sous-système, ton enseignement et ta classe.'),
          const SizedBox(height: 22),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nom complet', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _interfaceLanguage,
            decoration: const InputDecoration(labelText: 'Langue de navigation', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'fr', child: Text('Français')),
              DropdownMenuItem(value: 'en', child: Text('English')),
            ],
            onChanged: (v) { if (v != null) setState(() => _interfaceLanguage = v); },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _pathwayId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Classe / filière / série', border: OutlineInputBorder()),
            items: _pathways.map((p) => DropdownMenuItem<String>(
              value: p['id'].toString(),
              child: Text(_label(p), overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: (v) => setState(() => _pathwayId = v),
          ),
          const SizedBox(height: 8),
          Text('Les parcours affichés proviennent du catalogue actuellement présent dans Supabase. Les entrées en cours de vérification sont signalées dans le catalogue et ne constituent pas une validation ministérielle.',
            style: Theme.of(context).textTheme.bodySmall),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: _saving ? const CircularProgressIndicator() : const Text('Enregistrer mon profil'),
            ),
          ),
        ],
      ),
    );
  }
}
