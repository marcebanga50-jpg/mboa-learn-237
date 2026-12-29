import 'mboa_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

const _green = Color(0xFF087A45);
const _ink = Color(0xFF17324D);
const _paper = Color(0xFFF7F8F5);

enum CatalogStatus { approved, verified, needsReview, draft, rejected }

class CatalogProgram {
  final String title, subsystem, level, className, subject, source, sourceType, year;
  final CatalogStatus status;
  final int? hours;
  const CatalogProgram({
    required this.title, required this.subsystem, required this.level,
    required this.className, required this.subject, required this.source,
    required this.sourceType, required this.year, required this.status,
    this.hours,
  });
}

const _programs = <CatalogProgram>[
  CatalogProgram(title: 'Curriculum primaire – Niveau 2', subsystem: 'Francophone', level: 'Primaire', className: 'CE1–CE2', subject: 'Toutes disciplines', source: 'MINEDUB · copie hébergée eBASE', sourceType: 'Copie tierce', year: '2018', status: CatalogStatus.verified, hours: 690),
  CatalogProgram(title: 'Curriculum primaire – Level III', subsystem: 'Anglophone', level: 'Primary', className: 'Class 5–6', subject: 'All subjects', source: 'MINEDUB · copie hébergée eBASE', sourceType: 'Copie tierce', year: '2018', status: CatalogStatus.verified),
  CatalogProgram(title: 'Physique – Seconde C', subsystem: 'Francophone', level: 'Secondaire général', className: 'Seconde C', subject: 'Physique', source: 'MINESEC · projet de programme PDF', sourceType: 'Projet à confirmer', year: 'À confirmer', status: CatalogStatus.needsReview, hours: 72),
  CatalogProgram(title: 'SVTEEHB – Seconde C', subsystem: 'Francophone', level: 'Secondaire général', className: 'Seconde C', subject: 'SVTEEHB', source: 'MINESEC · programme PDF', sourceType: 'Source ministérielle', year: 'À confirmer', status: CatalogStatus.verified, hours: 50),
  CatalogProgram(title: 'Informatique – Terminale TI', subsystem: 'Francophone', level: 'Secondaire général', className: 'Terminale TI', subject: 'Informatique', source: 'MINESEC · programme juillet 2020', sourceType: 'Source ministérielle', year: '2020', status: CatalogStatus.needsReview, hours: 210),
  CatalogProgram(title: 'Histoire – Terminale ESG', subsystem: 'Francophone', level: 'Secondaire général', className: 'Terminale', subject: 'Histoire', source: 'MINESEC · programme PDF', sourceType: 'Source ministérielle', year: 'À confirmer', status: CatalogStatus.verified, hours: 72),
  CatalogProgram(title: 'Cinematic Art – 0736', subsystem: 'Anglophone', level: 'GCE Advanced Level', className: 'Advanced Level', subject: 'Cinematic Art', source: 'GCE Board · syllabus', sourceType: 'Organisme officiel d’examen', year: '2025', status: CatalogStatus.verified),
  CatalogProgram(title: 'Curriculum maternel francophone', subsystem: 'Francophone', level: 'Maternelle', className: 'Maternelle', subject: 'Toutes disciplines', source: 'Copie Scribd · original à confirmer', sourceType: 'Copie tierce', year: '2018', status: CatalogStatus.needsReview, hours: 720),
];

class CatalogAdminPage extends StatefulWidget {
  const CatalogAdminPage({super.key});
  @override
  State<CatalogAdminPage> createState() => _CatalogAdminPageState();
}

class _CatalogAdminPageState extends State<CatalogAdminPage> {
  String _query = '';
  String _subsystem = 'Tous';
  String _status = 'Tous';
  CatalogProgram? _selected;

  String _statusLabel(CatalogStatus s) => switch (s) {
    CatalogStatus.approved => 'Approuvé',
    CatalogStatus.verified => 'Vérifié',
    CatalogStatus.needsReview => 'À vérifier',
    CatalogStatus.draft => 'Brouillon',
    CatalogStatus.rejected => 'Rejeté',
  };

  Color _statusColor(CatalogStatus s) => switch (s) {
    CatalogStatus.approved => Colors.green,
    CatalogStatus.verified => const Color(0xFF247A55),
    CatalogStatus.needsReview => Colors.deepOrange,
    CatalogStatus.draft => Colors.blueGrey,
    CatalogStatus.rejected => Colors.red,
  };

  List<CatalogProgram> get _filtered => _programs.where((p) {
    final q = _query.toLowerCase();
    final matchesQuery = q.isEmpty || '${p.title} ${p.className} ${p.subject} ${p.source}'.toLowerCase().contains(q);
    final matchesSystem = _subsystem == 'Tous' || p.subsystem == _subsystem;
    final matchesStatus = _status == 'Tous' || _statusLabel(p.status) == _status;
    return matchesQuery && matchesSystem && matchesStatus;
  }).toList();

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Row(children: [
          Icon(Icons.menu_book_rounded, color: _green),
          SizedBox(width: 10),
          Text('MBOA LEARN 237', style: TextStyle(color: _ink, fontWeight: FontWeight.w900, fontSize: 17)),
        ]),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 14), child: Chip(
            avatar: const Icon(Icons.admin_panel_settings_outlined, size: 17),
            label: const Text('Espace administrateur – aperçu'),
            backgroundColor: const Color(0xFFFFF1D6),
          )),
          if (MboaSupabaseConfig.isConfigured)
            IconButton(
              tooltip: 'Se déconnecter',
              onPressed: () async {
                await MboaAuthService.instance.signOut();
                if (mounted) Navigator.of(context).pop();
              },
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Catalogue pédagogique', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: _ink)),
          const SizedBox(height: 6),
          const Text('Inventorier, vérifier et suivre les programmes scolaires du Cameroun.',
            style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          _notice(),
          const SizedBox(height: 18),
          LayoutBuilder(builder: (context, c) {
            final count = c.maxWidth > 650 ? 4 : 2;
            return GridView.count(
              crossAxisCount: count, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.85,
              children: [
                _metric('Programmes listés', '${_programs.length}', Icons.library_books_outlined, _green),
                _metric('À vérifier', '${_programs.where((p) => p.status == CatalogStatus.needsReview).length}', Icons.fact_check_outlined, Colors.deepOrange),
                _metric('Vérifiés', '${_programs.where((p) => p.status == CatalogStatus.verified).length}', Icons.verified_outlined, Colors.blue),
                _metric('Approuvés', '${_programs.where((p) => p.status == CatalogStatus.approved).length}', Icons.publish_outlined, Colors.green),
              ],
            );
          }),
          const SizedBox(height: 22),
          const Text('Rechercher dans le catalogue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _ink)),
          const SizedBox(height: 10),
          TextField(
            decoration: InputDecoration(
              hintText: 'Classe, matière, série ou document…',
              prefixIcon: const Icon(Icons.search),
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 8, children: [
            _filter('Sous-système', _subsystem, ['Tous','Francophone','Anglophone'], (v) => setState(() => _subsystem = v)),
            _filter('Statut', _status, ['Tous','À vérifier','Vérifié','Approuvé','Brouillon','Rejeté'], (v) => setState(() => _status = v)),
          ]),
          const SizedBox(height: 18),
          if (wide && _selected != null)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 3, child: _programList()),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: _detail(_selected!)),
            ])
          else ...[
            _programList(),
            if (_selected != null) ...[const SizedBox(height: 14), _detail(_selected!)],
          ],
          const SizedBox(height: 24),
          const Text('Prochaine étape : connecter ce catalogue à la base Supabase indépendante de MBOA LEARN 237.',
            style: TextStyle(color: Colors.black54, fontSize: 12)),
        ]),
      ))),
    );
  }

  Widget _notice() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: const Color(0xFFFFF5DF), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFEED8A8))),
    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.info_outline, color: Colors.deepOrange),
      SizedBox(width: 10),
      Expanded(child: Text('Aperçu de démonstration : ces fiches sont des exemples de collecte. Elles ne sont pas encore enregistrées dans une base distante et aucune n’est publiée pour les élèves. Les statuts ne valent pas validation réglementaire.',
        style: TextStyle(fontSize: 12, height: 1.4))),
    ]),
  );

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

  Widget _filter(String label, String value, List<String> values, ValueChanged<String> onChanged) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: DropdownButtonHideUnderline(child: DropdownButton<String>(
      value: value, hint: Text(label), items: values.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
      onChanged: (v) { if (v != null) onChanged(v); },
    )),
  );

  Widget _programList() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('${_filtered.length} résultat(s)', style: const TextStyle(fontWeight: FontWeight.w700, color: _ink)),
    const SizedBox(height: 8),
    if (_filtered.isEmpty) const Padding(padding: EdgeInsets.all(22), child: Text('Aucun programme ne correspond à ces filtres.')),
    for (final p in _filtered) Card(
      color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: _selected == p ? _green : Colors.black12)),
      child: ListTile(
        onTap: () => setState(() => _selected = p),
        leading: CircleAvatar(backgroundColor: _green.withOpacity(.09), child: const Icon(Icons.menu_book_outlined, color: _green)),
        title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w800, color: _ink)),
        subtitle: Text('${p.subsystem} · ${p.className} · ${p.subject}', maxLines: 2),
        trailing: _statusChip(p.status),
      ),
    ),
  ]);

  Widget _statusChip(CatalogStatus s) => Chip(
    label: Text(_statusLabel(s), style: TextStyle(fontSize: 11, color: _statusColor(s), fontWeight: FontWeight.w700)),
    backgroundColor: _statusColor(s).withOpacity(.09),
    side: BorderSide.none, visualDensity: VisualDensity.compact,
  );

  Widget _detail(CatalogProgram p) => Card(
    color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Expanded(child: Text('Fiche du programme', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _ink))), IconButton(onPressed: () => setState(() => _selected = null), icon: const Icon(Icons.close))]),
      Text(p.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8), _statusChip(p.status),
      const Divider(height: 24),
      _field('Sous-système', p.subsystem),
      _field('Ordre / niveau', p.level),
      _field('Classe / série', p.className),
      _field('Matière', p.subject),
      _field('Année / version', p.year),
      _field('Volume horaire trouvé', p.hours == null ? 'Non renseigné' : '${p.hours} h (à contrôler)'),
      _field('Nature de la source', p.sourceType),
      _field('Provenance', p.source),
      const SizedBox(height: 10),
      const Text('Contrôle administrateur', style: TextStyle(fontWeight: FontWeight.w800, color: _ink)),
      const SizedBox(height: 6),
      const Text('Les actions de validation seront activées après connexion sécurisée à Supabase et journalisation serveur.',
        style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4)),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.verified_outlined), label: const Text('Valider (connexion requise)')),
    ])),
  );

  Widget _field(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 118, child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
    ]),
  );
}
