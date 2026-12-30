import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'admin/admin_login_page.dart';
import 'admin/mboa_auth_service.dart';
import 'student/student_auth_page.dart';
import 'student/student_profile_page.dart';
import 'role_login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (MboaSupabaseConfig.isConfigured) {
    await Supabase.initialize(url: MboaSupabaseConfig.url, publishableKey: MboaSupabaseConfig.publishableKey);
  }
  runApp(const MboaLearnApp());
}

const green = Color(0xFF087A45);
const ink = Color(0xFF17324D);
const paper = Color(0xFFF7F8F5);

class MboaLearnApp extends StatelessWidget {
  const MboaLearnApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MBOA LEARN 237', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: green), scaffoldBackgroundColor: paper),
    home: const WelcomePage(),
  );
}

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 72});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(size * .25)),
    child: Icon(Icons.menu_book_rounded, color: Colors.white, size: size * .58),
  );
}

class MboaLogoArtwork extends StatelessWidget {
  const MboaLogoArtwork({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final s = constraints.biggest.shortestSide;
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF087A45), Color(0xFF00452C)],
          ),
        ),
        child: Stack(alignment: Alignment.center, children: [
          Positioned(top: s * .08, left: s * .08, right: s * .08,
            child: Container(height: s * .07,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(colors: [
                  Color(0xFF078A48), Color(0xFFCE2638), Color(0xFFFFD12E),
                ]),
              ),
            ),
          ),
          Positioned(top: s * .16, left: 0, right: 0,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _studentIcon(s, const Color(0xFFE8F5EE), Icons.tablet_mac_rounded),
              SizedBox(width: s * .04),
              _studentIcon(s, const Color(0xFFFFE6A1), Icons.menu_book_rounded),
            ]),
          ),
          Positioned(top: s * .48, left: s * .07, right: s * .07,
            child: Container(height: s * .12,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD34E),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3))],
              ),
              child: const Center(child: Icon(Icons.school_rounded, color: Color(0xFF123B2A), size: 34)),
            ),
          ),
          Positioned(bottom: s * .14, left: 0, right: 0,
            child: Column(children: [
              FittedBox(fit: BoxFit.scaleDown,
                child: Text('MBOA LEARN 237',
                  style: TextStyle(fontSize: s * .115, fontWeight: FontWeight.w900,
                    letterSpacing: -.5, color: Colors.white,
                    shadows: const [Shadow(color: Colors.black54, blurRadius: 5, offset: Offset(1, 2))]),
                ),
              ),
              SizedBox(height: s * .025),
              Container(width: s * .66, height: s * .035,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(colors: [
                    Color(0xFF078A48), Color(0xFFCE2638), Color(0xFFFFD12E),
                  ]),
                ),
              ),
            ]),
          ),
          Positioned(bottom: s * .035, child: Icon(Icons.star_rounded,
            color: const Color(0xFFFFD34E), size: s * .075)),
        ]),
      );
    },
  );

  Widget _studentIcon(double size, Color tint, IconData icon) => Container(
    width: size * .29, height: size * .29,
    decoration: BoxDecoration(
      color: Colors.white, shape: BoxShape.circle,
      border: Border.all(color: const Color(0xFFFFD34E), width: 2),
      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))],
    ),
    child: Icon(icon, size: size * .16, color: const Color(0xFF087A45)),
  );
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _openStudent(BuildContext context) async {
    final signedIn = await Navigator.push<bool>(context,
      MaterialPageRoute(builder: (_) => const StudentAuthPage()));
    if (signedIn == true && context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentProfilePage()));
    }
  }

  Animation<double> _part(double begin, double end) => CurvedAnimation(
    parent: _entrance,
    curve: Interval(begin, end, curve: Curves.easeOutCubic),
  );

  @override
  Widget build(BuildContext context) {
    final roles = <_RoleCardData>[
      _RoleCardData('Espace élève', 'Cours, exercices et défis', Icons.school_rounded,
        const Color(0xFF087A45), () => _openStudent(context)),
      _RoleCardData('Espace enseignant', 'Enseigner et accompagner', Icons.co_present_rounded,
        const Color(0xFFCE2638), () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const RoleLoginPage(role: 'teacher')))),
      _RoleCardData('Espace administrateur', 'Administration et contrôle', Icons.admin_panel_settings_rounded,
        const Color(0xFF075C3A), () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const AdminLoginPage()))),
      _RoleCardData('Espace parent', 'Suivre la progression', Icons.family_restroom_rounded,
        const Color(0xFFE5A900), () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const RoleLoginPage(role: 'parent')))),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFEAF5EF), Color(0xFFFFFFFF), Color(0xFFFFF7E5)]),
        ),
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 650;
            final logoSize = (constraints.maxWidth * .48).clamp(154.0, 218.0);
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: wide ? 42 : 20, vertical: 18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 850),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    FadeTransition(
                      opacity: _part(0, .72),
                      child: SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, -.10), end: Offset.zero).animate(_part(0, .72)),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(18, 24, 18, 23),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                              colors: [Color(0xFF07834A), Color(0xFF005A35), Color(0xFF064B31)]),
                            boxShadow: [BoxShadow(color: green.withValues(alpha: .24), blurRadius: 30, offset: const Offset(0, 13))],
                          ),
                          child: Column(children: [
                            Container(
                              width: logoSize, height: logoSize,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(logoSize * .22),
                                border: Border.all(color: const Color(0xFFFFD34E), width: 4),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .20), blurRadius: 18, offset: const Offset(0, 7))],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(logoSize * .17),
                                child: const MboaLogoArtwork(),
                              ),
                            ),
                            const SizedBox(height: 19),
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Colors.white, Color(0xFFFFE18A), Colors.white],
                              ).createShader(bounds),
                              child: const Text('MBOA LEARN 237',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2, color: Colors.white,
                                  shadows: [Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 3))])),
                            ),
                            const SizedBox(height: 8),
                            const Text('La plateforme éducative camerounaise',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: .2)),
                            const SizedBox(height: 19),
                            FractionallySizedBox(
                              widthFactor: .88,
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .16), blurRadius: 8, offset: const Offset(0, 3))],
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF168A50), Color(0xFF168A50), Color(0xFFCE2638), Color(0xFFFFD12E), Color(0xFFFFD12E)],
                                    stops: [0, .30, .52, .75, 1],
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    FadeTransition(
                      opacity: _part(.30, .82),
                      child: SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, .14), end: Offset.zero).animate(_part(.30, .82)),
                        child: Column(children: const [
                          Text("Apprends aujourd'hui. Dirige demain.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ink, letterSpacing: -.2)),
                          SizedBox(height: 8),
                          Text('Bienvenue ! Choisis ton espace pour continuer.',
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 23),
                    for (var index = 0; index < roles.length; index++) ...[
                      FadeTransition(
                        opacity: _part(.42 + index * .10, .88 + index * .03),
                        child: SlideTransition(
                          position: Tween<Offset>(begin: const Offset(.12, .08), end: Offset.zero)
                              .animate(_part(.42 + index * .10, .88 + index * .03)),
                          child: _AnimatedRoleCard(item: roles[index]),
                        ),
                      ),
                      if (index != roles.length - 1) const SizedBox(height: 14),
                    ],
                    const SizedBox(height: 25),
                    FadeTransition(
                      opacity: _part(.72, 1),
                      child: Column(children: const [
                        Text('FRANÇAIS  •  ENGLISH',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.w900, color: green)),
                        SizedBox(height: 9),
                        Text('Une éducation qui ouvre les portes de demain.',
                          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black45, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _AnimatedRoleCard extends StatefulWidget {
  final _RoleCardData item;
  const _AnimatedRoleCard({required this.item});
  @override
  State<_AnimatedRoleCard> createState() => _AnimatedRoleCardState();
}

class _AnimatedRoleCardState extends State<_AnimatedRoleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return AnimatedScale(
      scale: _pressed ? .975 : 1,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.white,
        elevation: _pressed ? 2 : 5,
        shadowColor: item.color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(23),
        child: InkWell(
          borderRadius: BorderRadius.circular(23),
          onTap: item.onTap,
          onHighlightChanged: (value) => setState(() => _pressed = value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 17),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: item.color.withValues(alpha: _pressed ? .55 : .22), width: _pressed ? 2 : 1.2),
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Colors.white, item.color.withValues(alpha: .035)],
              ),
            ),
            child: Row(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: _pressed ? .18 : .11),
                  borderRadius: BorderRadius.circular(_pressed ? 22 : 18),
                ),
                child: Icon(item.icon, color: item.color, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ink)),
                  const SizedBox(height: 5),
                  Text(item.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w600)),
                ],
              )),
              const SizedBox(width: 8),
              AnimatedSlide(
                offset: _pressed ? const Offset(.16, 0) : Offset.zero,
                duration: const Duration(milliseconds: 180),
                child: Icon(Icons.arrow_forward_ios_rounded, size: 17, color: item.color),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _RoleCardData {
  final String title, subtitle;
  final IconData icon;  final Color color;
  final VoidCallback onTap;
  const _RoleCardData(this.title, this.subtitle, this.icon, this.color, this.onTap);
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});
  @override
  Widget build(BuildContext context) => SelectionPage(
    title: 'Choisis ta langue / Choose your language',
    subtitle: 'La langue de navigation de l’application.',
    options: [
      Choice('Français', 'Continuer en français', Icons.translate, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EducationLevelPage(lang: 'fr')))),
      Choice('English', 'Continue in English', Icons.language, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EducationLevelPage(lang: 'en')))),
    ],
  );
}

class EducationLevelPage extends StatelessWidget {
  final String lang;
  const EducationLevelPage({super.key, required this.lang});
  bool get fr => lang == 'fr';
  @override
  Widget build(BuildContext context) => SelectionPage(
    title: fr ? 'Choisis ton niveau d’enseignement' : 'Choose your education level',
    subtitle: fr ? 'Éducation de base ou enseignement secondaire.' : 'Basic education or secondary education.',
    options: [
      Choice(fr ? 'Éducation de base' : 'Basic education', fr ? 'Maternelle et primaire' : 'Pre-primary and primary', Icons.child_care,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => BasicEducationStagePage(lang: lang)))),
      Choice(fr ? 'Enseignement secondaire' : 'Secondary education', fr ? 'Premier et second cycles' : 'Lower and upper secondary', Icons.school,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubsystemPage(lang: lang, educationLevel: 'secondary')))),
    ],
  );
}

class BasicEducationStagePage extends StatelessWidget {
  final String lang;
  const BasicEducationStagePage({super.key, required this.lang});
  @override
  Widget build(BuildContext context) {
    final fr = lang == 'fr';
    return SelectionPage(
      title: fr ? 'Choisis le cycle' : 'Choose the stage',
      subtitle: fr ? 'Maternelle ou primaire' : 'Pre-primary or primary',
      options: [
        Choice(fr ? 'Maternelle' : 'Nursery', fr ? 'Petite à Grande Section' : 'Nursery 1 to Nursery 3', Icons.child_care,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubsystemPage(lang: lang, educationLevel: 'nursery')))),
        Choice(fr ? 'Primaire' : 'Primary', fr ? 'SIL à CM2' : 'Class One to Class Six', Icons.school,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubsystemPage(lang: lang, educationLevel: 'primary')))),
      ],
    );
  }
}

class SubsystemPage extends StatelessWidget {
  final String lang, educationLevel;
  const SubsystemPage({super.key, required this.lang, required this.educationLevel});
  bool get fr => lang == 'fr';
  @override
  Widget build(BuildContext context) => SelectionPage(
    title: fr ? 'Choisis ton sous-système' : 'Choose your subsystem',
    subtitle: fr ? 'Les programmes diffèrent selon le sous-système.' : 'Curricula differ by subsystem.',
    options: [
      Choice(fr ? 'Francophone' : 'French-speaking', fr ? 'Programmes en français' : 'French-language curriculum', Icons.menu_book,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => (educationLevel == 'primary' || educationLevel == 'nursery')
          ? ClassListPage(lang: lang, technical: false, subsystem: 'francophone', educationOrder: educationLevel)
          : EducationTypePage(lang: lang, subsystem: 'francophone', educationLevel: educationLevel)))),
      Choice(fr ? 'Anglophone' : 'English-speaking', fr ? 'Programmes en anglais' : 'English-language curriculum', Icons.public,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => (educationLevel == 'primary' || educationLevel == 'nursery')
          ? ClassListPage(lang: lang, technical: false, subsystem: 'anglophone', educationOrder: educationLevel)
          : EducationTypePage(lang: lang, subsystem: 'anglophone', educationLevel: educationLevel)))),
    ],
  );
}

class EducationTypePage extends StatelessWidget {
  final String lang, subsystem, educationLevel;
  const EducationTypePage({super.key, required this.lang, required this.subsystem, required this.educationLevel});
  bool get fr => lang == 'fr';
  @override
  Widget build(BuildContext context) {
    final types = educationLevel == 'primary'
      ? [Choice(fr ? 'Enseignement général' : 'General education', fr ? 'Programme de l’éducation de base' : 'Basic education curriculum', Icons.school,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClassListPage(lang: lang, technical: false, subsystem: subsystem, educationOrder: 'primary'))))]
      : [
          Choice(fr ? 'Enseignement général' : 'General education', fr ? 'Classes et séries du secondaire général' : 'General secondary classes and streams', Icons.school,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClassListPage(lang: lang, technical: false, subsystem: subsystem, educationOrder: 'secondary_general')))),
          Choice(fr ? 'Enseignement technique' : 'Technical education', fr ? 'Parcours et spécialités techniques' : 'Technical pathways and specialties', Icons.engineering,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClassListPage(lang: lang, technical: true, subsystem: subsystem, educationOrder: 'secondary_technical')))),
        ];
    return SelectionPage(
      title: fr ? 'Choisis le type d’enseignement' : 'Choose the type of education',
      subtitle: fr ? 'Sélectionne ton parcours.' : 'Select your pathway.',
      options: types,
    );
  }
}

String _trackFor(Map<String, dynamic> row) {
  final stream = (row['stream_name'] ?? '').toString().trim();
  if (stream.isNotEmpty) return stream;
  final specialty = (row['specialty_name'] ?? '').toString().trim();
  return specialty.isNotEmpty ? specialty : 'Tronc commun';
}

bool _matchesSelectedTrack(Map<String, dynamic> row, String track) {
  final rowTrack = _trackFor(row);
  if (track == 'Tronc commun') return rowTrack == 'Tronc commun';
  // A selected series or foreign language keeps common subjects visible.
  if (rowTrack == 'Tronc commun') return true;
  if (rowTrack == track) return true;
  // Series A language paths are labelled "Série A — Espagnol" while
  // the common A-series subjects are stored under stream_name "A".
  if (track.startsWith('Série ') && track.contains(' — ')) {
    final seriesCode = track.split(' — ').first.replaceFirst('Série ', '').trim();
    if (rowTrack == seriesCode) return true;
  }
  return track.endsWith('— ' + rowTrack) ||
      track.startsWith(rowTrack + ' —');
}

Future<List<Map<String, dynamic>>> _loadPathways({required bool technical, required String subsystem, String? educationOrder}) async {
  if (!MboaSupabaseConfig.isConfigured) {
    throw Exception('Le catalogue pédagogique sera disponible après configuration de la connexion.');
  }
  final order = educationOrder ?? (technical ? 'secondary_technical' : 'secondary_general');
  final rows = await Supabase.instance.client
      .from('curriculum_pathways')
      .select('id,subsystem,education_order,level_position,class_name,stream_group,stream_code,specialty_name,verification_status')
      .eq('subsystem', subsystem)
      .eq('education_order', order)
      // Public visibility is enforced by the Supabase RLS policy.
      .order('level_position', ascending: true);
  return (rows as List)
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();
}

Future<List<Map<String, dynamic>>> _loadCurriculum({required bool technical, required String subsystem, String? educationOrder}) async {
  if (!MboaSupabaseConfig.isConfigured) throw Exception('Le catalogue pédagogique sera disponible après configuration de la connexion.');
  final orders = educationOrder != null ? [educationOrder] : (technical ? ['secondary_technical', 'vocational'] : ['secondary_general']);
  final rows = await Supabase.instance.client.from('curriculum_programs')
    .select('id,education_order,subsystem,level_name,class_name,stream_name,specialty_name,subject_name,language_code,verification_status')
    .eq('subsystem', subsystem).inFilter('verification_status', ['needs_review', 'verified', 'approved']).inFilter('education_order', orders)
    .order('level_name').order('class_name').order('subject_name');
  return (rows as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

String _canonicalClass(String value) {
  final normalized = value.trim().toLowerCase();
  const aliases = {
    'sixième': '6e', '6ème': '6e', '6e': '6e',
    'cinquième': '5e', '5ème': '5e', '5e': '5e',
    'quatrième': '4e', '4ème': '4e', '4e': '4e',
    'troisième': '3e', '3ème': '3e', '3e': '3e',
    'seconde': '2nde', '2nde': '2nde',
    'première': '1ere', '1ère': '1ere', '1ere': '1ere',
    'terminale': 'Tle', 'tle': 'Tle',
  };
  return aliases[normalized] ?? value.trim();
}

class ClassListPage extends StatelessWidget {
  final String lang, subsystem;
  final bool technical;
  final String educationOrder;
  const ClassListPage({super.key, required this.lang, required this.technical, required this.subsystem, this.educationOrder = 'secondary_general'});
  bool get fr => lang == 'fr';
  @override
  Widget build(BuildContext context) => CatalogChoicePage(
    title: fr ? 'Choisis ta classe' : 'Choose your class',
    subtitle: fr ? 'Les classes proviennent du catalogue pédagogique validé.' : 'Classes come from the approved curriculum catalogue.',
    load: _loadPathways(technical: technical, subsystem: subsystem, educationOrder: educationOrder),
    values: (rows) {
      final ordered = rows.where((r) => r['class_name'] != null).toList()
        ..sort((a, b) => (a['level_position'] as int).compareTo(b['level_position'] as int));
      final raw = ordered.map((r) => _canonicalClass(r['class_name'].toString())).toSet().toList();
      if (subsystem == 'francophone' && educationOrder == 'secondary_general') {
        const names = {'6e': 'Sixième', '5e': 'Cinquième', '4e': 'Quatrième', '3e': 'Troisième', '2nde': 'Seconde', '1ere': 'Première', 'Tle': 'Terminale'};
        const order = ['6e', '5e', '4e', '3e', '2nde', '1ere', 'Tle'];        final available = {...raw, '2nde', '1ere', 'Tle'};
        return order.where(available.contains).map((value) => names[value]!).toList();
      }
      return raw;
    },
    onChoose: (value) {
      const rawNames = {'Sixième': '6e', 'Cinquième': '5e', 'Quatrième': '4e', 'Troisième': '3e', 'Seconde': '2nde', 'Première': '1ere', 'Terminale': 'Tle'};
      final className = _canonicalClass(rawNames[value] ?? value);
      if (educationOrder == 'primary' || educationOrder == 'nursery' || (subsystem == 'francophone' && (className == '6e' || className == '5e'))) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectListPage(lang: lang, technical: technical, subsystem: subsystem, className: className, track: 'Tronc commun', educationOrder: educationOrder)));
      } else if (subsystem == 'francophone' && (className == '4e' || className == '3e')) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => LanguageChoicePage(lang: lang, className: className, subsystem: subsystem, series: null)));
      } else if (subsystem == 'francophone' && (className == '2nde' || className == '1ere' || className == 'Tle')) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => GeneralSeriesPage(lang: lang, className: className, subsystem: subsystem)));
      } else {
        Navigator.push(context, MaterialPageRoute(builder: (_) => TrackListPage(lang: lang, technical: technical, subsystem: subsystem, className: className)));
      }
    },
  );
}

class GeneralSeriesPage extends StatelessWidget {
  final String lang, className, subsystem;
  const GeneralSeriesPage({super.key, required this.lang, required this.className, required this.subsystem});
  @override
  Widget build(BuildContext context) => SelectionPage(
    title: lang == 'fr' ? 'Choisis ta série' : 'Choose your series',
    subtitle: className,
    options: ['A', 'C', 'D'].map((code) => Choice('Série $code',
      lang == 'fr' ? 'Parcours de la série $code' : 'Series $code pathway',
      Icons.school, () {
        if (code == 'A') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => LanguageChoicePage(
            lang: lang, className: className, subsystem: subsystem, series: code)));
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectListPage(
            lang: lang, technical: false, subsystem: subsystem, className: className, track: code)));
        }
      })).toList(),
  );
}

class LanguageChoicePage extends StatelessWidget {
  final String lang, className, subsystem;
  final String? series;
  const LanguageChoicePage({super.key, required this.lang, required this.className, required this.subsystem, required this.series});
  @override
  Widget build(BuildContext context) {
    const languages = ['Espagnol', 'Allemand', 'Anglais', 'Italien', 'Arabe', 'Chinois', 'Portugais'];
    return SelectionPage(
      title: lang == 'fr' ? 'Choisis ta langue vivante' : 'Choose your foreign language',
      subtitle: series == null ? className : '$className • Série $series',
      options: languages.map((name) => Choice(name, lang == 'fr' ? 'Parcours de langue vivante' : 'Foreign-language pathway',
        Icons.language, () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectListPage(
          lang: lang, technical: false, subsystem: subsystem, className: className,
          track: series == null ? name : 'Série $series — $name'))))).toList(),
    );
  }
}

class TrackListPage extends StatelessWidget {
  final String lang, subsystem, className;
  final bool technical;
  const TrackListPage({super.key, required this.lang, required this.technical, required this.subsystem, required this.className});
  bool get fr => lang == 'fr';
  @override
  Widget build(BuildContext context) => CatalogChoicePage(
    title: fr ? 'Choisis ta filière ou série' : 'Choose your stream or specialty',
    subtitle: className,
    load: _loadPathways(technical: technical, subsystem: subsystem),
    values: (rows) {
      final classRows = rows.where((r) => r['class_name'] == className).toList();
      final groups = classRows.map((r) => (r['stream_group'] ?? '').toString().trim())
          .where((s) => s.isNotEmpty).toSet().toList()..sort();
      return groups.isEmpty && classRows.isNotEmpty ? ['Tronc commun'] : groups;
    },
    onChoose: (value) => Navigator.push(context, MaterialPageRoute(builder: (_) =>
      SpecialtyListPage(lang: lang, technical: technical, subsystem: subsystem, className: className, streamGroup: value))),
  );
}

class SpecialtyListPage extends StatelessWidget {
  final String lang, subsystem, className, streamGroup;
  final bool technical;
  const SpecialtyListPage({super.key, required this.lang, required this.technical, required this.subsystem, required this.className, required this.streamGroup});
  bool get fr => lang == 'fr';
  @override
  Widget build(BuildContext context) => CatalogChoicePage(
    title: technical
        ? (fr ? 'Choisis ta spécialité' : 'Choose your specialty')
        : (fr ? 'Choisis ta série' : 'Choose your series'),
    subtitle: '$className • $streamGroup',
    load: _loadPathways(technical: technical, subsystem: subsystem),
    values: (rows) {
      final groupRows = rows.where((r) => r['class_name'] == className &&
          (streamGroup == 'Tronc commun'
              ? (r['stream_group'] == null || (r['stream_group'] ?? '').toString().trim().isEmpty)
              : r['stream_group'] == streamGroup)).toList();
      final specialties = groupRows.map((r) {
        final code = (r['stream_code'] ?? '').toString().trim();
        final name = (r['specialty_name'] ?? '').toString().trim();
        if (code.isEmpty && name.isEmpty) return '';
        if (code.isEmpty) return name;
        return name.isEmpty ? code : '$code — $name';
      }).where((s) => s.isNotEmpty).toSet().toList()..sort();
      return specialties.isEmpty && groupRows.isNotEmpty ? ['Tronc commun'] : specialties;
    },
    onChoose: (value) => Navigator.push(context, MaterialPageRoute(builder: (_) =>
      SubjectListPage(lang: lang, technical: technical, subsystem: subsystem, className: className, track: value))),
  );
}

bool educationOrderForClass(String className) {
  return ['Petite Section', 'Moyenne Section', 'Grande Section', 'Nursery 1', 'Nursery 2', 'Nursery 3', 'SIL', 'CP', 'CE1', 'CE2', 'CM1', 'CM2'].contains(className);
}

class SubjectListPage extends StatelessWidget {
  final String lang, subsystem, className, track;
  final bool technical;
  final String? educationOrder;
  const SubjectListPage({super.key, required this.lang, required this.technical, required this.subsystem, required this.className, required this.track, this.educationOrder});
  bool get fr => lang == 'fr';
  @override
  Widget build(BuildContext context) => CatalogChoicePage(
    title: fr ? 'Matières de la filière' : 'Subjects in this stream',
    subtitle: '$className • $track',
    load: _loadCurriculum(technical: technical, subsystem: subsystem, educationOrder: educationOrder ?? (educationOrderForClass(className) ? (['Petite Section', 'Moyenne Section', 'Grande Section', 'Nursery 1', 'Nursery 2', 'Nursery 3'].contains(className) ? 'nursery' : 'primary') : null)),
    values: (rows) {
      final primary = educationOrderForClass(className);
      final commonClass = ['6e', '5e'].contains(className);
      final selected = rows.where((r) {
        if (_canonicalClass((r['class_name'] ?? '').toString()) != className) return false;
        // Primary classes and 6e/5e show the complete common subject list.
        if (primary || commonClass) return true;
        return _matchesSelectedTrack(r, track);
      });
      return selected.map((r) => (r['subject_name'] ?? '').toString())
          .where((s) => s.isNotEmpty).toSet().toList()..sort();
    },
    onChoose: (subject) => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectHomePage(
      lang: lang, technical: technical, subsystem: subsystem, className: className,
      track: track, subject: subject, educationOrder: educationOrder))),
  );
}


Future<List<Map<String, dynamic>>> _loadSubjectModules(String programId) async {
  final client = Supabase.instance.client;
  final versions = await client.from('curriculum_program_versions')
      .select('id').eq('program_id', programId).eq('is_current', true);
  final versionIds = (versions as List).map((v) => v['id'].toString()).toList();
  if (versionIds.isEmpty) return [];
  final modules = await client.from('curriculum_modules')
      .select('id,position,module_title,module_description')
      .inFilter('program_version_id', versionIds).order('position');
  return (modules as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

Future<List<Map<String, dynamic>>> _loadChapterItems(String moduleId) async {
  final rows = await Supabase.instance.client.from('curriculum_learning_items')
      .select('id,parent_item_id,item_type,position,title,description')
      .eq('module_id', moduleId).order('position');
  return (rows as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

class SubjectHomePage extends StatelessWidget {
  final String lang, subsystem, className, track, subject;
  final bool technical;
  final String? educationOrder;
  const SubjectHomePage({super.key, required this.lang, required this.technical,
    required this.subsystem, required this.className, required this.track, required this.subject, this.educationOrder});
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _loadCurriculum(technical: technical, subsystem: subsystem, educationOrder: educationOrder ?? (educationOrderForClass(className) ? (['Petite Section', 'Moyenne Section', 'Grande Section', 'Nursery 1', 'Nursery 2', 'Nursery 3'].contains(className) ? 'nursery' : 'primary') : null)),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      if (snapshot.hasError) return Scaffold(appBar: AppBar(title: Text(subject)), body: const _Message(title: 'Programme indisponible', message: 'Impossible de charger le programme annuel.'));
      final matches = (snapshot.data ?? []).where((r) => _canonicalClass((r['class_name'] ?? '').toString()) == className &&
        (r['subject_name'] ?? '').toString() == subject &&
        _matchesSelectedTrack(r, track)).toList();      if (matches.isEmpty) return Scaffold(appBar: AppBar(title: Text(subject)), body: const _Message(title: 'Programme annuel non renseigné', message: 'Les chapitres de cette matière seront affichés dès leur ajout et validation.'));
      return _SubjectModulesView(lang: lang, className: className, track: track, subject: subject, programId: matches.first['id'].toString());
    },
  );
}

class _SubjectModulesView extends StatelessWidget {
  final String lang, className, track, subject, programId;
  const _SubjectModulesView({required this.lang, required this.className, required this.track, required this.subject, required this.programId});
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _loadSubjectModules(programId),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      if (snapshot.hasError) return Scaffold(appBar: AppBar(title: Text(subject)), body: const _Message(title: 'Programme indisponible', message: 'Impossible de charger les chapitres.'));
      final modules = snapshot.data ?? [];
      if (modules.isEmpty) return Scaffold(appBar: AppBar(title: Text(subject)), body: const _Message(title: 'Programme annuel non renseigné', message: 'Les chapitres de cette matière seront affichés dès leur ajout et validation.'));
      return Scaffold(appBar: AppBar(title: Text(subject)), body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Programme annuel', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: ink)),
        Text('$className • $track', style: const TextStyle(color: Colors.black54)),
        for (final module in modules) Card(color: Colors.white, elevation: 0, child: ListTile(
          title: Text(module['module_title'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text((module['module_description'] ?? '').toString()),
          trailing: const Icon(Icons.chevron_right, color: green),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterListPage(
            lang: lang, subject: subject, moduleId: module['id'].toString(),
            moduleTitle: module['module_title'].toString()))),
        )),
      ]));
    },
  );
}

class ChapterListPage extends StatelessWidget {
  final String lang, subject, moduleId, moduleTitle;
  const ChapterListPage({super.key, required this.lang, required this.subject,
    required this.moduleId, required this.moduleTitle});
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _loadChapterItems(moduleId),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      if (snapshot.hasError) return Scaffold(appBar: AppBar(title: Text(subject)), body: const _Message(title: 'Contenu indisponible', message: 'Impossible de charger les chapitres.'));
      final items = snapshot.data ?? [];
      final chapters = items.where((r) => r['item_type'] == 'chapter').toList();
      final lessons = items.where((r) => r['item_type'] == 'lesson').toList();
      if (chapters.isEmpty && lessons.isEmpty) return Scaffold(appBar: AppBar(title: Text(subject)), body: const _Message(title: 'Aucun contenu disponible', message: 'Le programme annuel de cette matière n’a pas encore été renseigné.'));
      return Scaffold(appBar: AppBar(title: Text(subject)), body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(moduleTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: ink)),
        if (chapters.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text('Chapitres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
          for (final chapter in chapters) Card(color: Colors.white, elevation: 0, child: ListTile(
            title: Text(chapter['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right, color: green),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CoursePage(lang: lang, subject: subject, chapter: chapter))),
          )),
        ],
        if (lessons.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(chapters.isEmpty ? 'Leçons disponibles' : 'Leçons non rattachées à un chapitre', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
          for (final lesson in lessons) Card(color: Colors.white, elevation: 0, child: ListTile(
            title: Text(lesson['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right, color: green),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CoursePage(lang: lang, subject: subject, chapter: lesson))),
          )),
        ],
      ]));
    },
  );
}

class CoursePage extends StatelessWidget {
  final String lang, subject;
  final Map<String, dynamic> chapter;
  const CoursePage({super.key, required this.lang, required this.subject, required this.chapter});
  @override
  Widget build(BuildContext context) {
    final description = (chapter['description'] ?? '').toString().trim();
    return Scaffold(appBar: AppBar(title: Text(subject)), body: ListView(padding: const EdgeInsets.all(22), children: [
      Text(chapter['title'].toString(), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: ink)),
      const SizedBox(height: 18),
      Text(description.isEmpty
        ? (lang == 'fr' ? 'Le contenu détaillé de ce cours n’a pas encore été ajouté par l’administration.' : 'The detailed lesson content has not yet been added by the administrator.')
        : description, style: const TextStyle(fontSize: 16, height: 1.6)),
    ]));
  }
}

class CatalogChoicePage extends StatelessWidget {
  final String title, subtitle;
  final Future<List<Map<String, dynamic>>> load;
  final List<String> Function(List<Map<String, dynamic>>) values;
  final ValueChanged<String> onChoose;
  const CatalogChoicePage({super.key, required this.title, required this.subtitle, required this.load, required this.values, required this.onChoose});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MBOA LEARN 237')),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: load,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return _Message(
          title: 'Catalogue indisponible',
          message: 'Impossible de charger les programmes. Vérifie la connexion puis réessaie.\n\nDétail technique : ${snapshot.error}',
        );
        final choices = values(snapshot.data ?? []);
        if (choices.isEmpty) return _Message(title: 'Aucune donnée validée pour le moment', message: 'Cette partie sera renseignée à partir des programmes officiels vérifiés. Aucune classe, filière ou matière fictive ne sera affichée.');
        return ListView(padding: const EdgeInsets.all(20), children: [
          Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 6), Text(subtitle, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 20),
          for (final value in choices) Card(
            color: Colors.white, elevation: 0,
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFFE7F2EC), child: Icon(Icons.school_outlined, color: green)),
              title: Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: const Icon(Icons.chevron_right, color: green),
              onTap: () => onChoose(value),
            ),
          ),
        ]);
      },
    ),
  );
}

class SelectionPage extends StatelessWidget {
  final String title, subtitle;
  final List<Choice> options;
  const SelectionPage({super.key, required this.title, required this.subtitle, required this.options});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MBOA LEARN 237')),
    body: ListView(padding: const EdgeInsets.all(22), children: [
      const BrandMark(size: 62), const SizedBox(height: 24),
      Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: ink)),
      const SizedBox(height: 8), Text(subtitle, style: const TextStyle(color: Colors.black54, height: 1.4)),
      const SizedBox(height: 24),
      for (final option in options) Card(
        color: Colors.white, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding: const EdgeInsets.all(14),
          leading: CircleAvatar(backgroundColor: const Color(0xFFE7F2EC), child: Icon(option.icon, color: green)),
          title: Text(option.title, style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
          subtitle: Text(option.subtitle),
          trailing: const Icon(Icons.chevron_right, color: green),
          onTap: option.onTap,
        ),
      ),
    ]),
  );
}

class Choice {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const Choice(this.title, this.subtitle, this.icon, this.onTap);
}

class _Message extends StatelessWidget {
  final String title, message;
  const _Message({required this.title, required this.message});
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.info_outline, size: 48, color: green),
      const SizedBox(height: 14), Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: ink)),
      const SizedBox(height: 8), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, height: 1.5)),
    ]),
  ));
}
// Build trigger: validate the corrected learner navigation source.