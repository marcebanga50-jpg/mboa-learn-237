import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentSubjectsPage extends StatefulWidget {
  final String pathwayId;
  const StudentSubjectsPage({super.key, required this.pathwayId});

  @override
  State<StudentSubjectsPage> createState() => _StudentSubjectsPageState();
}

class _StudentSubjectsPageState extends State<StudentSubjectsPage> {
  bool _loading = true;
  String? _error;
  String _className = '';
  List<Map<String, dynamic>> _subjects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final client = Supabase.instance.client;
      final pathway = await client.from('curriculum_pathways')
          .select('subsystem,education_order,class_name,stream_group,stream_code,specialty_name')
          .eq('id', widget.pathwayId).single();

      var query = client.from('curriculum_programs')
          .select('subject_name,language_code,source_title,source_url')
          .eq('subsystem', pathway['subsystem'])
          .eq('education_order', pathway['education_order'])
          .eq('class_name', pathway['class_name'])
          .eq('verification_status', 'verified');

      final specialty = pathway['specialty_name']?.toString();
      final streamCode = pathway['stream_code']?.toString();
      if (specialty != null && specialty.isNotEmpty) {
        query = query.eq('specialty_name', specialty);
      } else if (streamCode != null && streamCode.isNotEmpty) {
        query = query.eq('stream_name', streamCode);
      }

      final rows = await query.order('subject_name');
      if (!mounted) return;
      setState(() {
        _className = pathway['class_name']?.toString() ?? '';
        _subjects = (rows as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = 'Chargement du programme impossible : $e'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('Mes matières')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Programme de $_className', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('Seules les matières dont le programme a été vérifié sont affichées.'),
          const SizedBox(height: 18),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red))
          else if (_subjects.isEmpty)
            const Card(child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Aucune matière vérifiée n’est encore publiée pour ce parcours. Le catalogue existe, mais ses entrées sont toujours en cours de vérification. Aucune matière non vérifiée ne sera présentée comme officielle.'),
            ))
          else
            ..._subjects.map((subject) => Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(subject['subject_name']?.toString() ?? ''),
                subtitle: Text(subject['source_title']?.toString() ?? 'Source pédagogique'),
              ),
            )),
        ],
      ),
    );
  }
}
