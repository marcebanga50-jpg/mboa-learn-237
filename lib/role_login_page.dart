import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'teacher/teacher_workspace_page.dart';
import 'parent/parent_workspace_page.dart';

class RoleLoginPage extends StatefulWidget {
  final String role;
  const RoleLoginPage({super.key,required this.role});
  @override State<RoleLoginPage> createState()=>_RoleLoginPageState();
}
class _RoleLoginPageState extends State<RoleLoginPage>{
  final _email=TextEditingController(),_password=TextEditingController();
  bool _busy=false; String? _error;
  @override void dispose(){_email.dispose();_password.dispose();super.dispose();}
  Future<void> _login()async{
    setState(()=>{_busy=true,_error=null});
    try{
      final response=await Supabase.instance.client.auth.signInWithPassword(email:_email.text.trim(),password:_password.text);
      final role=(response.user?.appMetadata['role']??'').toString();
      if(role!=widget.role){await Supabase.instance.client.auth.signOut();throw Exception('Ce compte ne possède pas le rôle requis.');}
      if(!mounted)return;
      Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>widget.role=='teacher'?const TeacherWorkspacePage():const ParentWorkspacePage()));
    }catch(e){if(mounted)setState(()=>_error=e.toString());}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.role=='teacher'?'Connexion enseignant':'Connexion parent')),
    body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:460),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Icon(widget.role=='teacher'?Icons.co_present:Icons.family_restroom,size:64,color:const Color(0xFF087A45)),
      const SizedBox(height:20),
      Text(widget.role=='teacher'?'Espace enseignant':'Espace parent',textAlign:TextAlign.center,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900)),
      const SizedBox(height:22),
      TextField(controller:_email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Adresse e-mail',border:OutlineInputBorder())),
      const SizedBox(height:12),
      TextField(controller:_password,obscureText:true,decoration:const InputDecoration(labelText:'Mot de passe',border:OutlineInputBorder())),
      if(_error!=null)Padding(padding:const EdgeInsets.only(top:12),child:Text(_error!,style:const TextStyle(color:Colors.red))),
      const SizedBox(height:18),
      FilledButton(onPressed:_busy?null:_login,child:Text(_busy?'Connexion…':'Se connecter')),
    ])))),
  );
}
