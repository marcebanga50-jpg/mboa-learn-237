import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ParentWorkspacePage extends StatefulWidget {
  const ParentWorkspacePage({super.key});
  @override State<ParentWorkspacePage> createState()=>_ParentWorkspacePageState();
}
class _ParentWorkspacePageState extends State<ParentWorkspacePage>{
  bool _loading=true; String? _error;
  List<Map<String,dynamic>> _links=[],_notifications=[];\n  final Map<String,Map<String,dynamic>> _progressByChild={};
  @override void initState(){super.initState();_load();}
  Future<void> _load()async{
    try{
      final c=Supabase.instance.client; final u=c.auth.currentUser;
      if(u==null)throw Exception('Connecte-toi avec ton compte parent.');
      final rows=await c.from('parent_student_links').select('id,student_id,relationship_label,status,requested_at,approved_at').eq('parent_id',u.id).order('requested_at',ascending:false);
      final notices=await c.from('student_notifications').select('id,title,message,notification_type,read_at,created_at').eq('user_id',u.id).order('created_at',ascending:false).limit(30);
      final links=(rows as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
      _progressByChild.clear();
      for(final link in links.where((e)=>e['status']=='active')){
        final childId=link['student_id'].toString();
        final progress=await c.from('student_learning_progress').select('id,progress_percent,completed_at').eq('student_id',childId);
        final entries=(progress as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
        final avg=entries.isEmpty?0.0:entries.fold<double>(0,(sum,e)=>sum+((e['progress_percent'] as num?)?.toDouble()??0))/entries.length;
        _progressByChild[childId]={'count':entries.length,'average':avg,'completed':entries.where((e)=>e['completed_at']!=null).length};
      }
      if(!mounted)return;
      setState(()=>{_links=links,_notifications=(notices as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList(),_loading=false});
    }catch(e){if(mounted)setState(()=>{_error=e.toString(),_loading=false});}
  }
  Future<void> _read(String id)async{
    try{await Supabase.instance.client.from('student_notifications').update({'read_at':DateTime.now().toUtc().toIso8601String()}).eq('id',id);await _load();}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Mise à jour impossible : $e')));}
  }
  @override Widget build(BuildContext context){
    if(_loading)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    return Scaffold(appBar:AppBar(title:const Text('Espace parent'),actions:[IconButton(onPressed:_load,icon:const Icon(Icons.refresh))]),
      body:_error!=null?Center(child:Padding(padding:const EdgeInsets.all(20),child:Text(_error!))):ListView(padding:const EdgeInsets.all(18),children:[
        const Text('Mes enfants',style:TextStyle(fontSize:23,fontWeight:FontWeight.w900)),
        const SizedBox(height:8),
        const Text('Les informations scolaires sont accessibles uniquement après validation du rattachement du compte parent par l’administration.'),
        if(_links.isEmpty)const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('Aucun enfant n’est encore rattaché à ce compte. Contacte l’administration pour demander le rattachement sécurisé.'))),
        for(final link in _links)Card(child:ListTile(
          leading:const CircleAvatar(child:Icon(Icons.child_care)),
          title:Text('Élève • ${link['student_id'].toString().substring(0,8)}'),
          subtitle:Text('${link['relationship_label']??'Lien familial non précisé'} • ${link['status']}'
            '${link['status']=='active'?'\\nProgression : ${_progressByChild[link['student_id'].toString()]?['completed']??0} activité(s) terminée(s) sur ${_progressByChild[link['student_id'].toString()]?['count']??0} • moyenne ${((_progressByChild[link['student_id'].toString()]?['average'] as double?)??0).toStringAsFixed(0)} %':''}'),
          trailing:Icon(link['status']=='active'?Icons.verified:Icons.hourglass_top),
        )),
        const SizedBox(height:22),
        const Text('Notifications',style:TextStyle(fontSize:23,fontWeight:FontWeight.w900)),
        if(_notifications.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('Aucune notification pour le moment.')),
        for(final n in _notifications)Card(child:ListTile(
          leading:Icon(n['read_at']==null?Icons.notifications_active:Icons.notifications_none),
          title:Text(n['title'].toString()),
          subtitle:Text(n['message'].toString()),
          trailing:n['read_at']==null?IconButton(tooltip:'Marquer comme lu',onPressed:()=>_read(n['id'].toString()),icon:const Icon(Icons.done)):null,
        )),
      ]));
  }
}
