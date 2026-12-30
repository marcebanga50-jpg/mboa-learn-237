import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'student_activities_page.dart';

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
  final Map<String, List<Map<String, dynamic>>> _modulesByProgram = {};
  final Map<String, List<Map<String, dynamic>>> _itemsByModule = {};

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
          .select('id,subject_name,language_code,source_title,source_url')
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

      final programRows = await query.order('subject_name');
      final subjects = (programRows as List)
          .map((e) => Map<String, dynamic>.from(e as Map)).toList();

      if (subjects.isNotEmpty) {
        final programIds = subjects.map((e) => e['id'].toString()).toList();
        final versions = await client.from('curriculum_program_versions')
            .select('id,program_id')
            .inFilter('program_id', programIds)
            .eq('is_current', true);
        final versionRows = (versions as List)
            .map((e) => Map<String, dynamic>.from(e as Map)).toList();

        if (versionRows.isNotEmpty) {
          final versionIds = versionRows.map((e) => e['id'].toString()).toList();
          final moduleResult = await client.from('curriculum_modules')
              .select('id,program_version_id,position,module_title,module_description,duration_hours')
              .inFilter('program_version_id', versionIds)
              .order('position');
          final modules = (moduleResult as List)
              .map((e) => Map<String, dynamic>.from(e as Map)).toList();
          final programByVersion = {
            for (final v in versionRows) v['id'].toString(): v['program_id'].toString()
          };
          for (final module in modules) {
            final programId = programByVersion[module['program_version_id'].toString()];
            if (programId != null) {
              (_modulesByProgram[programId] ??= []).add(module);
            }
          }

          if (modules.isNotEmpty) {
            final moduleIds = modules.map((e) => e['id'].toString()).toList();
            final itemResult = await client.from('curriculum_learning_items')
                .select('id,module_id,parent_item_id,item_type,position,title,description,duration_hours,source_page_start,source_page_end')
                .inFilter('module_id', moduleIds)
                .order('position');
            for (final raw in (itemResult as List)) {
              final item = Map<String, dynamic>.from(raw as Map);
              (_itemsByModule[item['module_id'].toString()] ??= []).add(item);
            }
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _className = pathway['class_name']?.toString() ?? '';
        _subjects = subjects;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = 'Chargement du programme impossible : $e'; _loading = false; });
    }
  }

  Widget _moduleCard(Map<String, dynamic> module) {
    final id = module['id'].toString();
    final items = _itemsByModule[id] ?? [];
    return ExpansionTile(
      title: Text(module['module_title']?.toString() ?? 'Module'),
      subtitle: Text('${items.length} élément(s) pédagogique(s)'),
      children: items.map((item) => ListTile(
        dense: true,
        leading: Icon(item['item_type'] == 'chapter' ? Icons.menu_book : Icons.article_outlined),
        title: Text(item['title']?.toString() ?? ''),
        subtitle: item['description'] == null ? null : Text(item['description'].toString()),
      )).toList(),
    );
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
          const Text('Les matières, modules et chapitres affichés proviennent des versions pédagogiques vérifiées.'),
          const SizedBox(height: 18),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red))
          else if (_subjects.isEmpty)
            const Card(child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Aucune matière vérifiée n’est encore publiée pour ce parcours. Les données en cours de vérification restent masquées afin de ne pas les présenter comme officielles.'),
            ))
          else
            ..._subjects.map((subject) {
              final id = subject['id'].toString();
              final modules = _modulesByProgram[id] ?? [];
              return Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(subject['subject_name']?.toString() ?? ''),
                  subtitle: Text('${modules.length} module(s)'),
                  children: [
                    ListTile(
                      leading: const Icon(Icons.play_circle_outline, color: Color(0xFF087A45)),
                      title: const Text('Cours, vidéos et exercices'),
                      subtitle: const Text('Ouvrir les contenus publiés par les enseignants'),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudentActivitiesPage(programId: id, subjectName: subject['subject_name']?.toString() ?? 'Matière'))),
                    ),
                    if (modules.isEmpty) const ListTile(title: Text('Aucun module publié pour cette version.'))
                    else ...modules.map(_moduleCard),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
