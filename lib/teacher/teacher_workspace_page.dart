import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TeacherWorkspacePage extends StatefulWidget {
  const TeacherWorkspacePage({super.key});
  @override State<TeacherWorkspacePage> createState() => _TeacherWorkspacePageState();
}
class _TeacherWorkspacePageState extends State<TeacherWorkspacePage> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _media = TextEditingController();
  final _form = GlobalKey<FormState>();
  String _kind = 'lesson';
  String? _programId;
  bool _loading = true, _saving = false;
  String? _error;
  List<Map<String,dynamic>> _programs = [], _mine = [];

  @override void initState() { super.initState(); _load(); }
  @override void dispose() { _title.dispose(); _body.dispose(); _media.dispose(); super.dispose(); }

  Future<void> _load() async {
    try {
      final c = Supabase.instance.client;
      final user = c.auth.currentUser;
      if (user == null) throw Exception('Connecte-toi avec ton compte enseignant.');
      final rows = await c.from('curriculum_programs').select('id,class_name,subject_name,stream_name,specialty_name').inFilter('verification_status',['verified','approved']).order('class_name').order('subject_name');
      final own = await c.from('learning_content').select('id,title,content_kind,status,created_at,rejection_reason').eq('created_by',user.id).order('created_at',ascending:false);
      if (!mounted) return;
      setState(() { _programs=(rows as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList(); _mine=(own as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList(); _loading=false; });
    } catch(e) { if(mounted)setState(()=>{_error=e.toString(),_loading=false}); }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate() || _programId==null) return;
    setState(()=>_saving=true);
    try {
      final user=Supabase.instance.client.auth.currentUser!;
      await Supabase.instance.client.from('learning_content').insert({
        'program_id':_programId,'content_kind':_kind,'title':_title.text.trim(),
        'body':_body.text.trim(),'media_url':_media.text.trim().isEmpty?null:_media.text.trim(),
        'created_by':user.id,'status':'pending_review'
      });
      _title.clear(); _body.clear(); _media.clear();
      await _load();
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Contenu envoyé à la modération.')));
    } catch(e) { if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Envoi impossible : $e'))); }
    finally { if(mounted)setState(()=>_saving=false); }
  }

  @override Widget build(BuildContext context) {
    if(_loading)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    return Scaffold(appBar:AppBar(title:const Text('Espace enseignant'),actions:[IconButton(onPressed:_load,icon:const Icon(Icons.refresh))]),
      body:_error!=null?Center(child:Padding(padding:const EdgeInsets.all(20),child:Text(_error!))):ListView(padding:const EdgeInsets.all(18),children:[
        const Text('Créer un contenu pédagogique',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
        const SizedBox(height:8),
        const Text('Les contenus soumis sont placés en attente de validation avant publication aux élèves.'),
        const SizedBox(height:14),
        if(_programs.isEmpty) const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('Aucun programme validé n’est disponible. L’administration doit d’abord valider le catalogue.'))),
        Form(key:_form,child:Column(children:[
          DropdownButtonFormField<String>(value:_kind,decoration:const InputDecoration(labelText:'Type de contenu'),items:const [
            DropdownMenuItem(value:'lesson',child:Text('Leçon')),
            DropdownMenuItem(value:'video',child:Text('Cours vidéo')),
            DropdownMenuItem(value:'exercise',child:Text('Exercice')),
            DropdownMenuItem(value:'correction',child:Text('Correction')),
            DropdownMenuItem(value:'assessment',child:Text('Évaluation')),
          ],onChanged:(v)=>setState(()=>_kind=v??'lesson')),
          const SizedBox(height:10),
          DropdownButtonFormField<String>(value:_programId,decoration:const InputDecoration(labelText:'Classe et matière'),isExpanded:true,
            items:_programs.map((p){final id=p['id'].toString();final track=(p['stream_name']??p['specialty_name']??'').toString();return DropdownMenuItem(value:id,child:Text('${p['class_name']} • ${p['subject_name']} ${track.isEmpty?'':'• $track'}',overflow:TextOverflow.ellipsis));}).toList(),
            onChanged:(v)=>setState(()=>_programId=v),validator:(v)=>v==null?'Sélectionne un programme':null),
          const SizedBox(height:10),
          TextFormField(controller:_title,decoration:const InputDecoration(labelText:'Titre'),validator:(v)=>v==null||v.trim().isEmpty?'Titre obligatoire':null),
          const SizedBox(height:10),
          TextFormField(controller:_body,minLines:4,maxLines:10,decoration:const InputDecoration(labelText:'Contenu / consigne',alignLabelWithHint:true),validator:(v)=>v==null||v.trim().isEmpty?'Contenu obligatoire':null),
          const SizedBox(height:10),
          TextFormField(controller:_media,decoration:const InputDecoration(labelText:'Lien vidéo ou média (facultatif)'),keyboardType:TextInputType.url),
          const SizedBox(height:14),
          SizedBox(width:double.infinity,child:FilledButton(onPressed:_saving||_programs.isEmpty?null:_submit,child:Text(_saving?'Envoi…':'Soumettre à la modération'))),
        ])),
        const SizedBox(height:26),
        const Text('Mes contenus',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
        if(_mine.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('Aucun contenu soumis.')),
        for(final row in _mine)Card(child:ListTile(
          title:Text(row['title'].toString()),
          subtitle:Text('${row['content_kind']} • ${row['status']}${row['rejection_reason']==null?'':' • ${row['rejection_reason']}'}'),
          leading:Icon(row['status']=='published'?Icons.check_circle:Icons.hourglass_top),
        )),
      ]));
  }
}
