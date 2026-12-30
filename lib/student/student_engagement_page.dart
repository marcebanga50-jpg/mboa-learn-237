import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentEngagementPage extends StatefulWidget {
  final bool showChallenges;
  const StudentEngagementPage({super.key, required this.showChallenges});
  @override State<StudentEngagementPage> createState() => _StudentEngagementPageState();
}

class _StudentEngagementPageState extends State<StudentEngagementPage> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _challenges = [], _rewards = [], _progress = [], _points = [];
  Set<String> _joined = {};

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) throw Exception('Session élève introuvable.');
      final results = await Future.wait([
        client.from('learning_challenges').select('id,title,description,points_reward').eq('status', 'published').order('created_at', ascending: false),
        client.from('reward_catalog').select('id,title,description,points_cost').eq('active', true).order('points_cost'),
        client.from('student_learning_progress').select('id,progress_percent,last_opened_at').eq('student_id', user.id).order('last_opened_at', ascending: false),
        client.from('student_points_ledger').select('points,reason,created_at').eq('student_id', user.id).order('created_at', ascending: false),
        client.from('challenge_participations').select('challenge_id').eq('student_id', user.id),
      ]);
      if (!mounted) return;
      setState(() {
        _challenges = (results[0] as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
        _rewards = (results[1] as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
        _progress = (results[2] as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
        _points = (results[3] as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
        _joined = (results[4] as List).map((e) => e['challenge_id'].toString()).toSet();
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = 'Chargement impossible : $e'; _loading = false; });
    }
  }

  int get _totalPoints => _points.fold<int>(0, (sum, row) => sum + ((row['points'] as num?)?.toInt() ?? 0));

  Future<void> _join(String challengeId) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      await Supabase.instance.client.from('challenge_participations').insert({'challenge_id': challengeId, 'student_id': user.id});
      if (!mounted) return;
      setState(() => _joined.add(challengeId));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Participation enregistrée. Bonne chance !')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Inscription au défi impossible : $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)));
    return widget.showChallenges ? _buildChallenges() : _buildProgress();
  }

  Widget _buildChallenges() => RefreshIndicator(
    onRefresh: _load,
    child: ListView(padding: const EdgeInsets.all(18), children: [
      _pointsCard(),
      const SizedBox(height: 20),
      const Text('Défis disponibles', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      if (_challenges.isEmpty) const _EmptyCard(message: 'Aucun défi n’est publié pour le moment. Reviens bientôt.'),
      for (final challenge in _challenges) Card(
        child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(challenge['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          if ((challenge['description'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(challenge['description'].toString())),
          const SizedBox(height: 8),
          Text('Récompense : ${challenge['points_reward']} points', style: const TextStyle(color: Color(0xFF087A45), fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerRight, child: FilledButton(
            onPressed: _joined.contains(challenge['id'].toString()) ? null : () => _join(challenge['id'].toString()),
            child: Text(_joined.contains(challenge['id'].toString()) ? 'Déjà inscrit' : 'Participer'),
          )),
        ])),
      ),
      const SizedBox(height: 20),
      const Text('Récompenses', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      if (_rewards.isEmpty) const _EmptyCard(message: 'Le catalogue de récompenses sera affiché dès sa publication par l’administration.'),
      for (final reward in _rewards) Card(child: ListTile(
        leading: const Icon(Icons.card_giftcard, color: Color(0xFF087A45)),
        title: Text(reward['title'].toString()),
        subtitle: Text((reward['description'] ?? '').toString()),
        trailing: Text('${reward['points_cost']} pts', style: const TextStyle(fontWeight: FontWeight.bold)),
      )),
    ]),
  );

  Widget _buildProgress() => RefreshIndicator(
    onRefresh: _load,
    child: ListView(padding: const EdgeInsets.all(18), children: [
      _pointsCard(),
      const SizedBox(height: 20),
      const Text('Mon apprentissage', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      if (_progress.isEmpty) const _EmptyCard(message: 'Ta progression apparaîtra ici lorsque tu commenceras les activités pédagogiques.'),
      for (final item in _progress) Card(child: ListTile(
        leading: const Icon(Icons.school_outlined, color: Color(0xFF087A45)),
        title: const Text('Activité pédagogique'),
        subtitle: Text('Dernière activité : ${_date(item['last_opened_at'])}'),
        trailing: Text('${((item['progress_percent'] as num?) ?? 0).toStringAsFixed(0)} %', style: const TextStyle(fontWeight: FontWeight.w900)),
      )),
      const SizedBox(height: 20),
      const Text('Historique des points', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      if (_points.isEmpty) const _EmptyCard(message: 'Tu n’as pas encore gagné de points.'),
      for (final point in _points) Card(child: ListTile(
        leading: const Icon(Icons.stars_outlined, color: Color(0xFF087A45)),
        title: Text(point['reason'].toString()),
        subtitle: Text(_date(point['created_at'])),
        trailing: Text('${(point['points'] as num).toInt() > 0 ? '+' : ''}${point['points']}', style: const TextStyle(fontWeight: FontWeight.w900)),
      )),
    ]),
  );

  Widget _pointsCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: const Color(0xFF087A45), borderRadius: BorderRadius.circular(18)),
    child: Row(children: [
      const Icon(Icons.stars_rounded, color: Colors.white, size: 38),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Mon solde de points', style: TextStyle(color: Colors.white70)),
        Text('$_totalPoints points', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 25)),
      ])),
    ]),
  );

  String _date(dynamic value) {
    if (value == null) return '—';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return '—';
    final local = parsed.toLocal();
    return '${local.day.toString().padLeft(2,'0')}/${local.month.toString().padLeft(2,'0')}/${local.year}';
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;
  const _EmptyCard({required this.message});
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Text(message, style: const TextStyle(color: Colors.black54))));
}
