import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'student_dashboard_page.dart';

class StudentOptionalLanguagePage extends StatefulWidget {
  final String pathwayId;
  const StudentOptionalLanguagePage({super.key, required this.pathwayId});

  @override
  State<StudentOptionalLanguagePage> createState() => _StudentOptionalLanguagePageState();
}

class _StudentOptionalLanguagePageState extends State<StudentOptionalLanguagePage> {
  List<Map<String, dynamic>> _options = [];
  String? _selectedId;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  SupabaseClient get _client => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('Session élève introuvable.');
      final rows = await _client.from('curriculum_pathway_languages')
          .select('id,language_code,is_required,display_order,curriculum_languages!inner(language_name)')
          .eq('pathway_id', widget.pathwayId)
          .eq('verification_status', 'verified')
          .eq('is_required', false)
          .order('display_order');
      final current = await _client.from('student_language_selections')
          .select('pathway_language_id')
          .eq('student_id', user.id)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _options = (rows as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
        _selectedId = current?['pathway_language_id']?.toString();
        if (_selectedId != null && !_options.any((e) => e['id'].toString() == _selectedId)) {
          _selectedId = null;
        }
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = 'Impossible de charger les langues autorisées : $e'; _loading = false; });
    }
  }

  Future<void> _save() async {
    final user = _client.auth.currentUser;
    if (user == null || _selectedId == null) return;
    setState(() { _saving = true; _error = null; });
    try {
      // Keep at most one optional language for this student.
      await _client.from('student_language_selections').delete().eq('student_id', user.id);
      await _client.from('student_language_selections').insert({
        'student_id': user.id,
        'pathway_language_id': _selectedId,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Langue facultative enregistrée.')),
      );
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => StudentDashboardPage(pathwayId: widget.pathwayId),
      ));
    } on PostgrestException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Enregistrement impossible. Réessaie.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('Langue facultative')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text('Choisis ta langue facultative', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Color(0xFF17324D))),
          const SizedBox(height: 8),
          const Text('Seules les langues officiellement associées et vérifiées pour ton parcours sont proposées. Les langues obligatoires restent dans ton programme.'),
          const SizedBox(height: 20),
          if (_options.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Aucune langue facultative vérifiée n’est actuellement publiée pour ce parcours. Tu peux continuer sans en sélectionner.'),
              ),
            )
          else
            ..._options.map((option) {
              final language = option['curriculum_languages'] as Map<String,dynamic>?;
              final name = language?['language_name']?.toString() ?? option['language_code'].toString();
              final id = option['id'].toString();
              return RadioListTile<String>(
                value: id,
                groupValue: _selectedId,
                title: Text(name),
                onChanged: (value) => setState(() => _selectedId = value),
              );
            }),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 18),
          if (_options.isNotEmpty)
            FilledButton(
              onPressed: _saving || _selectedId == null ? null : _save,
              child: _saving ? const CircularProgressIndicator() : const Text('Enregistrer mon choix'),
            ),
          OutlinedButton(
            onPressed: _saving ? null : () => Navigator.of(context).pushReplacement(MaterialPageRoute(
              builder: (_) => StudentDashboardPage(pathwayId: widget.pathwayId),
            )),
            child: const Text('Terminer / Continuer sans choix'),
          ),
        ],
      ),
    );
  }
}
