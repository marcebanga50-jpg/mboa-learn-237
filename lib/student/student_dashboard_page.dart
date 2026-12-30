import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'student_subjects_page.dart';
import 'student_engagement_page.dart';

class StudentDashboardPage extends StatefulWidget {
  final String pathwayId;
  const StudentDashboardPage({super.key,required this.pathwayId});
  @override State<StudentDashboardPage> createState()=>_StudentDashboardPageState();
}
class _StudentDashboardPageState extends State<StudentDashboardPage> {
  Map<String,dynamic>? _profile, _pathway;
  bool _loading=true;
  int _tab=0;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    try {
      final c=Supabase.instance.client;
      final user=c.auth.currentUser;
      if(user==null)throw Exception('Session introuvable');
      final p=await c.from('student_profiles').select('full_name,interface_language,pathway_id').eq('user_id',user.id).single();
      final w=await c.from('curriculum_pathways').select('subsystem,education_order,class_name,stream_group,stream_code,specialty_name').eq('id',widget.pathwayId).single();
      if(mounted)setState(()=>{_profile=p,_pathway=w,_loading=false});
    } catch(_){if(mounted)setState(()=>_loading=false);}
  }
  Future<void> _signOut() async {await Supabase.instance.client.auth.signOut();if(mounted)Navigator.of(context).popUntil((r)=>r.isFirst);}
  String get _classLabel {
    final p=_pathway??{};
    final parts=[p['class_name'],p['stream_code'],p['specialty_name']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).map((v)=>v.toString()).toList();
    return parts.join(' • ');
  }
  @override Widget build(BuildContext context) {
    if(_loading)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if(_pathway==null)return Scaffold(appBar:AppBar(title:const Text('Mon espace')),body:const Center(child:Text('Ton parcours scolaire est introuvable. Reconnecte-toi ou contacte l’administration.')));
    final name=(_profile?['full_name']??'Élève').toString();
    final lang=(_profile?['interface_language']??'fr').toString();
    final fr=lang=='fr';
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && mounted && _tab != 0) {
          setState(() => _tab = 0);
        }
      },
      child: Scaffold(
      appBar:AppBar(title:const Text('MBOA LEARN 237'),actions:[IconButton(tooltip:'Déconnexion',onPressed:_signOut,icon:const Icon(Icons.logout))]),
      body: _tab==0 ? ListView(padding:const EdgeInsets.all(18),children:[
        Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:const Color(0xFF087A45),borderRadius:BorderRadius.circular(22)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(fr?'MON ESPACE D’APPRENTISSAGE':'MY LEARNING SPACE',style:const TextStyle(color:Colors.white70,fontSize:11,letterSpacing:1)),
          const SizedBox(height:8),Text('${fr?'Bonjour':'Hello'}, $name !',style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)),
          const SizedBox(height:14),Text(_classLabel,style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.bold)),
          Text((_pathway?['subsystem']=='anglophone'?'Anglophone':'Francophone')+' • '+((_pathway?['education_order']=='secondary_technical')?'Technique':(_pathway?['education_order']=='secondary_general'?'Secondaire général':'Éducation de base')),style:const TextStyle(color:Colors.white70)),
        ])),
        const SizedBox(height:22),Text(fr?'Mon espace de travail':'My learning workspace',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
        const SizedBox(height:12),
        _tile(Icons.menu_book_rounded,fr?'Mes matières':'My subjects',fr?'Accéder aux cours de ma classe':'Open my class subjects',()=>setState(()=>_tab=1)),
        _tile(Icons.play_circle_outline,fr?'Cours vidéo':'Video lessons',fr?'Retrouver les leçons en vidéo':'Explore video lessons',()=>setState(()=>_tab=1)),
        _tile(Icons.assignment_outlined,fr?'Exercices et corrections':'Exercises and answers',fr?'M’entraîner et consulter les corrections':'Practice and review corrections',()=>setState(()=>_tab=2)),
        _tile(Icons.emoji_events_outlined,fr?'Défis et récompenses':'Challenges and rewards',fr?'Voir les défis publiés et les récompenses':'View published challenges and rewards',()=>setState(()=>_tab=3)),
        _tile(Icons.insights_outlined,fr?'Ma progression':'My progress',fr?'Consulter mes activités et mes points':'Review my activity and points',()=>setState(()=>_tab=4)),
      ]) : _tab==1 ? StudentSubjectsPage(pathwayId:widget.pathwayId) : _tab==3 ? const StudentEngagementPage(showChallenges:true) : _tab==4 ? const StudentEngagementPage(showChallenges:false) : _comingSoon(fr),
      bottomNavigationBar:NavigationBar(selectedIndex:_tab,onDestinationSelected:(v)=>setState(()=>_tab=v),destinations:[
        NavigationDestination(icon:const Icon(Icons.home_outlined),selectedIcon:const Icon(Icons.home),label:fr?'Accueil':'Home'),
        NavigationDestination(icon:const Icon(Icons.menu_book_outlined),label:fr?'Cours':'Courses'),
        NavigationDestination(icon:const Icon(Icons.assignment_outlined),label:fr?'Exercices':'Practice'),
        NavigationDestination(icon:const Icon(Icons.emoji_events_outlined),label:fr?'Défis':'Challenges'),
        NavigationDestination(icon:const Icon(Icons.insights_outlined),label:fr?'Progrès':'Progress'),
      ]),
      ),
    );
  }
  Widget _tile(IconData icon,String title,String subtitle,VoidCallback tap)=>Card(color:Colors.white,elevation:0,child:ListTile(onTap:tap,leading:CircleAvatar(backgroundColor:const Color(0xFFE8F3EC),child:Icon(icon,color:const Color(0xFF087A45))),title:Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(subtitle),trailing:const Icon(Icons.chevron_right)));
  Widget _comingSoon(bool fr)=>Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.construction_outlined,size:54,color:Color(0xFF087A45)),const SizedBox(height:12),Text(fr?'Cette rubrique sera bientôt disponible.':'This section is coming soon.',textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),const SizedBox(height:8),Text(fr?'Les cours et matières de ta classe restent accessibles dans l’onglet Cours.':'Your class subjects remain available in the Courses tab.',textAlign:TextAlign.center)])));
}
