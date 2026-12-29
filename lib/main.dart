import 'admin/admin_login_page.dart';
import 'admin/mboa_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (MboaSupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: MboaSupabaseConfig.url,
      publishableKey: MboaSupabaseConfig.publishableKey,
    );
  }
  runApp(const MboaLearnApp());
}

const Color green = Color(0xFF087A45);
const Color red = Color(0xFFCE1126);
const Color gold = Color(0xFFF5C542);
const Color ink = Color(0xFF17324D);
const Color paper = Color(0xFFF7F8F5);

class MboaLearnApp extends StatelessWidget {
  const MboaLearnApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MBOA LEARN 237',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: green),
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(backgroundColor: paper, foregroundColor: ink, elevation: 0),
    ),
    home: const WelcomePage(),
  );
}

class Copy {
  final String lang;
  const Copy(this.lang);
  bool get fr => lang == 'fr';
  String get chooseLanguage => fr ? 'Choisis ta langue' : 'Choose your language';
  String get chooseSystem => fr ? 'Choisis ton système scolaire' : 'Choose your school system';
  String get chooseLevel => fr ? 'Choisis ton niveau' : 'Choose your level';
  String get francophone => fr ? 'Francophone' : 'French-speaking';
  String get anglophone => fr ? 'Anglophone' : 'English-speaking';
  String get continueLabel => fr ? 'Continuer' : 'Continue';
  String get dashboard => fr ? 'Mon espace d’apprentissage' : 'My learning space';
  String get welcome => fr ? 'Bienvenue sur MBOA LEARN 237' : 'Welcome to MBOA LEARN 237';
  String get subjectsTitle => fr ? 'Choisis une matière pour commencer' : 'Choose a subject to get started';
  String get progress => fr ? 'Ma progression' : 'My progress';
  String get lessons => fr ? 'Leçons' : 'Lessons';
  String get exercises => fr ? 'Exercices' : 'Exercises';
  String get exams => fr ? 'Examens' : 'Exams';
}

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 76});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .27),
      gradient: const LinearGradient(colors: [green, Color(0xFF075B38)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      boxShadow: [BoxShadow(color: green.withOpacity(.20), blurRadius: 20, offset: const Offset(0, 8))],
    ),
    child: Stack(alignment: Alignment.center, children: [
      Icon(Icons.menu_book_rounded, color: Colors.white, size: size * .55),
      Positioned(right: size * .12, top: size * .10, child: Icon(Icons.star_rounded, color: gold, size: size * .22)),
    ]),
  );
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
        mainAxisAlignment: MainAxisAlignment.center, children: [
          const BrandMark(size: 112),
          const SizedBox(height: 26),
          const Text('MBOA LEARN 237', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: ink, letterSpacing: .4)),
          const SizedBox(height: 10),
          const Text("Apprends aujourd'hui. Dirige demain.", textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, color: green, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          const Text('La plateforme éducative bilingue pensée pour le Cameroun.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.black54, height: 1.5)),
          const SizedBox(height: 34),
          SizedBox(width: double.infinity, height: 56, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguagePage())),
            child: const Text('Commencer / Get started', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminLoginPage())),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
            label: const Text('Espace administrateur · aperçu du catalogue'),
          ),
          const SizedBox(height: 20),
          const Text('FRANÇAIS  •  ENGLISH', style: TextStyle(color: Colors.black45, letterSpacing: 1.4, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      )),
    ))),
  );
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});
  @override
  Widget build(BuildContext context) => SelectionPage(
    title: 'Choisis ta langue / Choose your language',
    subtitle: 'Tu pourras modifier ce choix plus tard. / You can change this later.',
    children: [
      OptionTile(icon: Icons.translate_rounded, title: 'Français', subtitle: 'Continuer en français',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SystemPage(lang: 'fr')))),
      OptionTile(icon: Icons.language_rounded, title: 'English', subtitle: 'Continue in English',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SystemPage(lang: 'en')))),
    ],
  );
}

class SystemPage extends StatelessWidget {
  final String lang;
  const SystemPage({super.key, required this.lang});
  @override
  Widget build(BuildContext context) {
    final c = Copy(lang);
    return SelectionPage(title: c.chooseSystem,
      subtitle: c.fr ? 'Sélectionne le parcours de ton établissement.' : 'Select the pathway used by your school.',
      children: [
        OptionTile(icon: Icons.menu_book_rounded, title: c.francophone,
          subtitle: c.fr ? 'Programme francophone' : 'French-language curriculum',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelPage(lang: lang, system: 'francophone')))),
        OptionTile(icon: Icons.school_rounded, title: c.anglophone,
          subtitle: c.fr ? 'Programme anglophone' : 'English-language curriculum',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelPage(lang: lang, system: 'anglophone')))),
      ],
    );
  }
}

class LevelPage extends StatelessWidget {
  final String lang;
  final String system;
  const LevelPage({super.key, required this.lang, required this.system});
  List<String> get levels => system == 'francophone'
    ? ['Primaire', '6e / 5e / 4e / 3e', 'Seconde / Première / Terminale', 'Enseignement technique']
    : ['Primary', 'Form 1 / Form 2 / Form 3 / Form 4 / Form 5', 'Lower Sixth / Upper Sixth', 'Technical and vocational'];

  @override
  Widget build(BuildContext context) {
    final c = Copy(lang);
    return SelectionPage(title: c.chooseLevel,
      subtitle: c.fr ? 'Tu pourras préciser ta classe ensuite.' : 'You can select your exact class next.',
      children: [for (final level in levels) OptionTile(
        icon: Icons.auto_stories_rounded, title: level,
        subtitle: c.fr ? 'Parcours scolaire camerounais' : 'Cameroon learning pathway',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DashboardPage(lang: lang, system: system, level: level))),
      )],
    );
  }
}

class SelectionPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;
  const SelectionPage({super.key, required this.title, required this.subtitle, required this.children});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context))),
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          const BrandMark(size: 64), const SizedBox(height: 26),
          Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(color: Colors.black54, height: 1.5)),
          const SizedBox(height: 28), ...children,
        ],
      )),
    ))),
  );
}

class OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const OptionTile({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Material(color: Colors.white, borderRadius: BorderRadius.circular(18),
      child: InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: green.withOpacity(.09), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: green)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ink)),
            const SizedBox(height: 4), Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: green, size: 28),
        ])),
      ),
    ),
  );
}

class DashboardPage extends StatelessWidget {
  final String lang;
  final String system;
  final String level;
  const DashboardPage({super.key, required this.lang, required this.system, required this.level});
  @override
  Widget build(BuildContext context) {
    final c = Copy(lang);
    final subjects = lang == 'fr'
      ? ['Mathématiques', 'Français', 'Sciences', 'Informatique', 'Histoire-Géographie', 'Anglais']
      : ['Mathematics', 'English Language', 'Sciences', 'Computer Studies', 'History & Geography', 'French'];
    final icons = [Icons.calculate_rounded, Icons.menu_book_rounded, Icons.science_rounded, Icons.computer_rounded, Icons.public_rounded, Icons.translate_rounded];
    return Scaffold(
      appBar: AppBar(title: const Text('MBOA LEARN 237', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        leading: const Padding(padding: EdgeInsets.all(10), child: BrandMark(size: 34))),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: double.infinity, padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(colors: [green, Color(0xFF075B38)])),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.welcome, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                Text(c.dashboard, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                Text('$level • ${system == 'francophone' ? c.francophone : c.anglophone}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 24),
            Text(c.progress, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: StatCard(icon: Icons.menu_book_rounded, value: '0', label: c.lessons)),
              const SizedBox(width: 10),
              Expanded(child: StatCard(icon: Icons.edit_note_rounded, value: '0', label: c.exercises)),
              const SizedBox(width: 10),
              Expanded(child: StatCard(icon: Icons.assignment_turned_in_rounded, value: '0', label: c.exams)),
            ]),
            const SizedBox(height: 28),
            Text(c.subjectsTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 14),
            GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: subjects.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.65),
              itemBuilder: (context, index) => Container(padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(icons[index], color: green), const SizedBox(height: 8),
                  Text(subjects[index], style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Prototype 0.1 • Démonstration sans compte ni données sauvegardées',
              style: TextStyle(fontSize: 11, color: Colors.black45)),
          ],
        )),
      ))),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const StatCard({super.key, required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: [
      Icon(icon, color: green, size: 21), const SizedBox(height: 6),
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ink)),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.black54)),
    ]),
  );
}
