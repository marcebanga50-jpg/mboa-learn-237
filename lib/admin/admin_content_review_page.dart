import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminContentReviewPage extends StatefulWidget {
  const AdminContentReviewPage({super.key});
  @override State<AdminContentReviewPage> createState()=>_AdminContentReviewPageState();
}
class _AdminContentReviewPageState extends State<AdminContentReviewPage>{
  bool _loading=true; String? _error;
  List<Map<String,dynamic>> _items=[];
  @override void initState(){super.initState();_load();}
  Future<void> _load()async{
    try{
      final rows=await Supabase.instance.client.from('learning_content')
        .select('id,title,body,content_kind,media_url,status,created_at,created_by,rejection_reason')
        .eq('status','pending_review').order('created_at');
      if(!mounted)return;
      setState(()=>{_items=(rows as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList(),_loading=false,_error=null});
    }catch(e){if(mounted)setState(()=>{_error=e.toString(),_loading=false});}
  }
  Future<void> _review(Map<String,dynamic> item,bool publish)async{
    final controller=TextEditingController();
    final reason=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(
      title:Text(publish?'Publier ce contenu ?':'Rejeter ce contenu ?'),
      content:TextField(controller:controller,minLines:2,maxLines:4,decoration:InputDecoration(
        labelText:publish?'Note de validation (facultative)':'Motif du rejet (obligatoire)',
      )),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Annuler')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,controller.text.trim()),child:const Text('Confirmer')),
      ],
    ));
    controller.dispose();
    if(reason==null||(!publish&&reason.isEmpty))return;
    try{
      final user=Supabase.instance.client.auth.currentUser;
      await Supabase.instance.client.from('learning_content').update({
        'status':publish?'published':'rejected',
        'reviewed_by':user?.id,
        'reviewed_at':DateTime.now().toUtc().toIso8601String(),
        'rejection_reason':publish?null:reason,
      }).eq('id',item['id'].toString());
      if(!mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(publish?'Contenu publié.':'Contenu rejeté.')));
      await _load();
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Action impossible : $e')));}
  }
  @override Widget build(BuildContext context){
    return Scaffold(appBar:AppBar(title:const Text('Modération pédagogique'),actions:[IconButton(onPressed:_load,icon:const Icon(Icons.refresh))]),
      body:_loading?const Center(child:CircularProgressIndicator()):
      _error!=null?Center(child:Text(_error!)):
      _items.isEmpty?const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Aucun contenu en attente de modération.'))):
      ListView(padding:const EdgeInsets.all(16),children:[
        Text('${_items.length} contenu(s) à examiner',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
        const SizedBox(height:12),
        for(final item in _items)Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(item['title'].toString(),style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)),
          const SizedBox(height:4),
          Text('${item['content_kind']} • soumis le ${_date(item['created_at'])}',style:const TextStyle(color:Colors.black54)),
          if((item['body']??'').toString().isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(item['body'].toString(),maxLines:8,overflow:TextOverflow.ellipsis)),
          if((item['media_url']??'').toString().isNotEmpty)Padding(padding:const EdgeInsets.only(top:6),child:SelectableText(item['media_url'].toString())),
          const SizedBox(height:12),
          Wrap(spacing:8,children:[
            FilledButton.icon(onPressed:()=>_review(item,true),icon:const Icon(Icons.publish),label:const Text('Publier')),
            OutlinedButton.icon(onPressed:()=>_review(item,false),icon:const Icon(Icons.close),label:const Text('Rejeter')),
          ]),
        ]))),
      ]));
  }
  String _date(dynamic value){final d=DateTime.tryParse(value?.toString()??'');if(d==null)return '—';final x=d.toLocal();return '${x.day.toString().padLeft(2,'0')}/${x.month.toString().padLeft(2,'0')}/${x.year}';}
}
