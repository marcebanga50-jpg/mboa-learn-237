import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'mboa_auth_service.dart';
import 'admin_content_review_page.dart';

const _green = Color(0xFF087A45);
const _ink = Color(0xFF17324D);
const _paper = Color(0xFFF7F8F5);

class CatalogProgram {
  final String id, subsystem, order, level, className, subject, sourceType, sourceTitle, sourceUrl, status, language;
  final String? authority, regulation, notes;
  final int? startYear, endYear;
  final DateTime? createdAt;

  const CatalogProgram({
    required this.id, required this.subsystem, required this.order,
    required this.level, required this.className, required this.subject,
    required this.sourceType, required this.sourceTitle, required this.sourceUrl,
    required this.status, required this.language, this.authority, this.regulation,
    this.notes, this.startYear, this.endYear, this.createdAt,
  });

  factory CatalogProgram.fromMap(Map<String, dynamic> row) => CatalogProgram(
    id: row['id'] as String,
    subsystem: row['subsystem'] as String? ?? '—',
    order: row['education_order'] as String? ?? '—',
    level: row['level_name'] as String? ?? '—',
    className: row['class_name'] as String? ?? '—',
    subject: row['subject_name'] as String? ?? '—',
    sourceType: row['source_type'] as String? ?? '—',
    sourceTitle: row['source_title'] as String? ?? 'Source non précisée',
    sourceUrl: row['source_url'] as String? ?? '',
    status: row['verification_status'] as String? ?? 'draft',
    language: row['language_code'] as String? ?? '—',
    authority: row['authority_name'] as String?,
    regulation: row['regulatory_reference'] as String?,
    notes: row['verification_notes'] as String?,
    startYear: row['application_start_year'] as int?,
    endYear: row['application_end_year'] as int?,
    createdAt: row['created_at'] == null ? null : DateTime.tryParse(row['created_at'].toString()),
  );
}

class CatalogAdminPage extends StatefulWidget {
  const CatalogAdminPage({super.key});
  @override
  State<CatalogAdminPage> createState() => _CatalogAdminPageState();
}

class _CatalogAdminPageState extends State<CatalogAdminPage> {
  late Future<List<CatalogProgram>> _programsFuture;
  String _query = '';
  String _subsystem = 'Tous';
  String _status = 'Tous';
  CatalogProgram? _selected;

  @override
  void initState() {
    super.initState();
    _programsFuture = _loadPrograms();
  }

  Future<List<CatalogProgram>> _loadPrograms() async {
    final rows = await MboaAuthService.instance.client
      .from('curriculum_programs')
      .select('id,subsystem,education_order,level_name,class_name,subject_name,source_type,source_title,source_url,verification_status,language_code,authority_name,regulatory_reference,verification_notes,application_start_year,application_end_year,created_at')
      .order('created_at', ascending: false);
    return (rows as List).map((row) => CatalogProgram.fromMap(Map<String, dynamic>.from(row as Map))).toList();
  }

  void _refresh() => setState(() {
    _selected = null;
    _programsFuture = _loadPrograms();
  });

  Future<void> _review(CatalogProgram p, String status) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(status == 'verified' ? 'Vérifier ce programme' : 'Rejeter ce programme'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Motif obligatoire',
            hintText: 'Précise la source officielle et les contrôles effectués…',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Annuler')),
          FilledButton(onPressed: () {
            final value = controller.text.trim();
            if (value.isNotEmpty) Navigator.pop(dialogContext, value);
          }, child: const Text('Confirmer')),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || reason.trim().isEmpty || !mounted) return;
    try {
      await MboaAuthService.instance.client.rpc('review_curriculum_program', params: {
        'p_program_id': p.id,
        'p_new_status': status,
        'p_reason': reason.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(status == 'verified' ? 'Programme marqué comme vérifié.' : 'Programme rejeté.')),
      );
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Échec de la revue : $e')),
      );
    }
  }

  String _statusLabel(String status) => switch (status) {
    'approved' => 'Approuvé',
    'verified' => 'Vérifié',
    'needs_review' => 'À vérifier',
    'rejected' => 'Rejeté',
    'superseded' => 'Remplacé',
    _ => 'Brouillon',
  };

  Color _statusColor(String status) => switch (status) {
    'approved' => Colors.green,
    'verified' => const Color(0xFF247A55),
    'needs_review' => Colors.deepOrange,
    'rejected' => Colors.red,
    'superseded' => Colors.blueGrey,
    _ => Colors.blueGrey,
  };

  List<CatalogProgram> _filter(List<CatalogProgram> items) => items.where((p) {
    final q = _query.toLowerCase().trim();
    final matchesQuery = q.isEmpty || '${p.level} ${p.className} ${p.subject} ${p.sourceTitle} ${p.authority ?? ''}'.toLowerCase().contains(q);
    final matchesSystem = _subsystem == 'Tous' || p.subsystem == _subsystem.toLowerCase();
    final matchesStatus = _status == 'Tous' || _statusLabel(p.status) == _status;
    return matchesQuery && matchesSystem && matchesStatus;
  }).toList();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    appBar: AppBar(
      backgroundColor: Colors.white,
      title: const Row(children: [
        Icon(Icons.menu_book_rounded, color: _green), SizedBox(width: 10),
        Text('MBOA LEARN 237', style: TextStyle(color: _ink, fontWeight: FontWeight.w900, fontSize: 17)),
      ]),
      actions: [
        IconButton(tooltip: 'Modération des contenus', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminContentReviewPage())), icon: const Icon(Icons.fact_check_outlined)),
        IconButton(tooltip: 'Actualiser', onPressed: _refresh, icon: const Icon(Icons.refresh)),
        IconButton(tooltip: 'Se déconnecter', onPressed: () async {
          await MboaAuthService.instance.signOut();
          if (mounted) Navigator.of(context).pop();
        }, icon: const Icon(Icons.logout_rounded)),
      ],
    ),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1180),
      child: FutureBuilder<List<CatalogProgram>>(
        future: _programsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _errorState(snapshot.error);
          }
          final programs = snapshot.data ?? [];
          final filtered = _filter(programs);
          return ListView(padding: const EdgeInsets.all(20), children: [
            const Text('Catalogue pédagogique', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: _ink)),
            const SizedBox(height: 6),
            const Text('Données lues directement depuis la base Supabase de MBOA LEARN 237.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 18),
            _metrics(programs),
            const SizedBox(height: 22),
            const Text('Rechercher dans le catalogue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 10),
            TextField(
              decoration: InputDecoration(
                hintText: 'Classe, matière, série ou source…',
                prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 8, children: [
              _filterDropdown('Sous-système', _subsystem, const ['Tous','francophone','anglophone'], (v) => setState(() => _subsystem = v)),
              _filterDropdown('Statut', _status, const ['Tous','Brouillon','À vérifier','Vérifié','Approuvé','Rejeté','Remplacé'], (v) => setState(() => _status = v)),
            ]),
            const SizedBox(height: 18),
            if (programs.isEmpty) _emptyState()
            else if (filtered.isEmpty) const Padding(
              padding: EdgeInsets.all(24), child: Text('Aucun programme ne correspond à ces filtres.'),
            )
            else ...[
              Text('${filtered.length} programme(s)', style: const TextStyle(fontWeight: FontWeight.w700, color: _ink)),
              const SizedBox(height: 8),
              for (final p in filtered) _programTile(p),
              if (_selected != null) _detail(_selected!),
            ],
          ]);
        },
      ),
    ))),
  );

  Widget _metrics(List<CatalogProgram> items) {
    final count = (String s) => items.where((p) => p.status == s).length;
    return GridView.count(
      crossAxisCount: MediaQuery.sizeOf(context).width > 650 ? 4 : 2,
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.9,
      children: [
        _metric('Programmes en base', items.length.toString(), Icons.library_books_outlined, _green),
        _metric('À vérifier', count('needs_review').toString(), Icons.fact_check_outlined, Colors.deepOrange),
        _metric('Vérifiés', count('verified').toString(), Icons.verified_outlined, Colors.blue),
        _metric('Approuvés', count('approved').toString(), Icons.publish_outlined, Colors.green),
      ],
    );
  }

  Widget _metric(String label, String value, IconData icon, Color color) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
    child: Row(children: [
      Icon(icon, color: color, size: 23), const SizedBox(width: 9),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: _ink)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ])),
    ]),
  );

  Widget _filterDropdown(String label, String value, List<String> values, ValueChanged<String> changed) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: DropdownButtonHideUnderline(child: DropdownButton<String>(
      value: value, hint: Text(label),
      items: values.map((v) => DropdownMenuItem(value: v, child: Text(v == 'Tous' ? v : v[0].toUpperCase() + v.substring(1)))).toList(),
      onChanged: (v) { if (v != null) changed(v); },
    )),
  );

  Widget _programTile(CatalogProgram p) => Card(
    color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: _selected?.id == p.id ? _green : Colors.black12)),
    child: ListTile(
      onTap: () => setState(() => _selected = p),
      leading: CircleAvatar(backgroundColor: _green.withOpacity(.09), child: const Icon(Icons.menu_book_outlined, color: _green)),
      title: Text('${p.subject} · ${p.className}', style: const TextStyle(fontWeight: FontWeight.w800, color: _ink)),
      subtitle: Text('${p.subsystem} · ${p.order} · ${p.sourceTitle}', maxLines: 2),
      trailing: _statusChip(p.status),
    ),
  );

  Widget _statusChip(String status) => Chip(
    label: Text(_statusLabel(status), style: TextStyle(fontSize: 11, color: _statusColor(status), fontWeight: FontWeight.w700)),
    backgroundColor: _statusColor(status).withOpacity(.09), side: BorderSide.none,
    visualDensity: VisualDensity.compact,
  );

  Widget _detail(CatalogProgram p) => Card(
    color: Colors.white, elevation: 0, margin: const EdgeInsets.only(top: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Expanded(child: Text('Fiche du programme', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _ink))), IconButton(onPressed: () => setState(() => _selected = null), icon: const Icon(Icons.close))]),
      Text('${p.subject} · ${p.className}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8), _statusChip(p.status), const Divider(height: 24),
      _field('Sous-système', p.subsystem),
      _field('Ordre', p.order),
      _field('Niveau', p.level),
      _field('Classe / série', p.className),
      _field('Matière', p.subject),
      _field('Langue', p.language),
      _field('Autorité', p.authority ?? 'Non renseignée'),
      _field('Référence', p.regulation ?? 'Non renseignée'),
      _field('Source', p.sourceTitle),
      _field('Type de source', p.sourceType),
      _field('Années d’application', '${p.startYear?.toString() ?? '—'} – ${p.endYear?.toString() ?? '—'}'),
      if (p.notes?.isNotEmpty == true) _field('Notes', p.notes!),
      if (p.sourceUrl.isNotEmpty) TextButton.icon(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ouverture de la source à ajouter dans une prochaine version.'))),
        icon: const Icon(Icons.link), label: const Text('Source documentaire enregistrée'),
      ),
      const SizedBox(height: 12),
      const Text('La vérification doit être justifiée par une source officielle consultée. Cette action est journalisée.', style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4)),
      const SizedBox(height: 12),
      Wrap(spacing: 10, runSpacing: 8, children: [
        FilledButton.icon(
          onPressed: p.status == 'verified' ? null : () => _review(p, 'verified'),
          icon: const Icon(Icons.verified_outlined),
          label: const Text('Marquer vérifié'),
          style: FilledButton.styleFrom(backgroundColor: _green),
        ),
        OutlinedButton.icon(
          onPressed: p.status == 'rejected' ? null : () => _review(p, 'rejected'),
          icon: const Icon(Icons.block_outlined),
          label: const Text('Rejeter'),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
        ),
      ]),
    ])),
  );

  Widget _field(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 132, child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
    ]),
  );

  Widget _emptyState() => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: const Column(children: [
      Icon(Icons.inbox_outlined, size: 42, color: Colors.black38),
      SizedBox(height: 10),
      Text('La base est prête, mais le catalogue est encore vide.', style: TextStyle(fontWeight: FontWeight.w800, color: _ink)),
      SizedBox(height: 6),
      Text('Aucune fiche de programme n’a été importée. Les exemples de démonstration ont été retirés pour éviter de les confondre avec des données officielles.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, height: 1.4)),
    ]),
  );

  Widget _errorState(Object? error) => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.cloud_off_outlined, size: 42, color: Colors.deepOrange),
      const SizedBox(height: 12),
      const Text('Impossible de charger le catalogue Supabase.', style: TextStyle(fontWeight: FontWeight.w800, color: _ink)),
      const SizedBox(height: 8),
      const Text('Vérifie la connexion et les droits du compte administrateur, puis réessaie.', textAlign: TextAlign.center),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
    ]),
  ));
}
