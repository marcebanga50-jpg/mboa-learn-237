import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentActivitiesPage extends StatefulWidget {
  final String programId;
  final String subjectName;
  const StudentActivitiesPage({super.key,required this.programId,required this.subjectName});
  @override State<StudentActivitiesPage> createState()=>_StudentActivitiesPageState();
}
class _StudentActivitiesPageState extends State<StudentActivitiesPage>{
  bool _loading=true; String? _error; List<Map<String,dynamic>> _items=[];
  final Map<String,TextEditingController> _answers={};
  final Set<String> _sending={};
  @override void initState(){super.initState();_load();}
  @override void dispose(){for(final c in _answers.values){c.dispose();}super.dispose();}
  Future<void> _load()async{
    try{
      final rows=await Supabase.instance.client.from('learning_content')
        .select('id,title,body,content_kind,media_url,created_at')
        .eq('program_id',widget.programId).eq('status','published').order('created_at',ascending:false);
      if(!mounted)return;
      setState(()=>{_items=(rows as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList(),_loading=false,_error=null});
    }catch(e){if(mounted)setState(()=>{_error=e.toString(),_loading=false});}
  }
  Future<void> _submit(String id)async{
    final user=Supabase.instance.client.auth.currentUser;
    if(user==null)return;
    final answer=_answers[id]?.text.trim()??'';
    if(answer.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Écris ta réponse avant de l’envoyer.')));return;}
    setState(()=>_sending.add(id));
    try{
      await Supabase.instance.client.from('learning_submissions').insert({'content_id':id,'student_id':user.id,'answer_text':answer,'status':'submitted'});
      _answers[id]?.clear();
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Réponse envoyée à ton enseignant.')));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Envoi impossible : $e')));}
    finally{if(mounted)setState(()=>_sending.remove(id));}
  }
  @override Widget build(BuildContext context){
    return Scaffold(appBar:AppBar(title:Text(widget.subjectName)),body:_loading?const Center(child:CircularProgressIndicator()):
      _error!=null?Center(child:Text(_error!)):
      _items.isEmpty?const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Aucun cours ou exercice publié pour cette matière.'))):
      ListView(padding:const EdgeInsets.all(16),children:[
        Text('Cours et activités • ${widget.subjectName}',style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
        const SizedBox(height:12),
        for(final item in _items)Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(item['title'].toString(),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)),
          const SizedBox(height:5),
          Text(_kind(item['content_kind']),style:const TextStyle(color:Color(0xFF087A45),fontWeight:FontWeight.w700)),
          if((item['body']??'').toString().isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:SelectableText(item['body'].toString())),
          if((item['media_url']??'').toString().isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:SelectableText('Ressource : ${item['media_url']}')),
          if(item['content_kind']=='exercise'||item['content_kind']=='assessment')...[
            const SizedBox(height:12),
            TextField(controller:_answers.putIfAbsent(item['id'].toString(),()=>TextEditingController()),minLines:3,maxLines:8,decoration:const InputDecoration(labelText:'Ma réponse',border:OutlineInputBorder(),alignLabelWithHint:true)),
            const SizedBox(height:8),
            Align(alignment:Alignment.centerRight,child:FilledButton(onPressed:_sending.contains(item['id'].toString())?null:()=>_submit(item['id'].toString()),child:Text(_sending.contains(item['id'].toString())?'Envoi…':'Envoyer ma réponse'))),
          ],
        ]))),
      ]));
  }
  String _kind(dynamic value)=>switch(value?.toString()){ 'lesson'=>'Leçon','video'=>'Cours vidéo','exercise'=>'Exercice','correction'=>'Correction','assessment'=>'Évaluation',_=>'Ressource pédagogique'};
}
