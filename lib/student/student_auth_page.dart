import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentAuthPage extends StatefulWidget {
  const StudentAuthPage({super.key});
  @override
  State<StudentAuthPage> createState() => _StudentAuthPageState();
}

class _StudentAuthPageState extends State<StudentAuthPage> {
  final _identity = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _creating = false, _busy = false, _obscure = true, _loadingPathways = false;
  String? _error, _notice;
  String _language = 'fr', _level = 'primary', _subsystem = 'francophone', _order = 'primary';
  String? _className, _streamGroup, _pathwayId;
  List<Map<String,dynamic>> _pathways = [];

  @override
  void dispose() { _identity.dispose(); _password.dispose(); _name.dispose(); super.dispose(); }
  String get _value => _identity.text.trim();
  bool get _isEmail => _value.contains('@');
  bool get _technical => _order == 'secondary_technical';

  Future<void> _loadPathways() async {
    if (_pathways.isNotEmpty || _loadingPathways) return;
    setState(() => _loadingPathways = true);
    try {
      final rows = await Supabase.instance.client.from('curriculum_pathways')
        .select('id,subsystem,education_order,level_position,class_name,stream_group,stream_code,specialty_name,verification_status')
        .order('level_position');
      if (!mounted) return;
      setState(() { _pathways = (rows as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList(); _loadingPathways=false; });
    } catch (_) {
      if (mounted) setState(() { _loadingPathways=false; _error='Impossible de charger les classes. Vérifie la connexion et réessaie.'; });
    }
  }

  List<Map<String,dynamic>> get _matching => _pathways.where((p) =>
    p['subsystem']==_subsystem && p['education_order']==_order).toList();
  List<String> get _classes => _matching.map((p)=>p['class_name'].toString()).toSet().toList()
    ..sort((a,b) {
      int pos(String s) => (_matching.where((p)=>p['class_name']==s).first['level_position'] as num).toInt();
      return pos(a).compareTo(pos(b));
    });
  List<String> get _groups => _matching.where((p)=>p['class_name']==_className)
    .map((p)=>(p['stream_group']??'').toString()).where((s)=>s.isNotEmpty).toSet().toList()..sort();
  List<Map<String,dynamic>> get _options => _matching.where((p)=>p['class_name']==_className &&
    (_groups.isEmpty || p['stream_group']==_streamGroup)).toList();
  String _pathLabel(Map<String,dynamic> p) {
    final code=(p['stream_code']??'').toString(), specialty=(p['specialty_name']??'').toString();
    if(code.isEmpty && specialty.isEmpty) return p['class_name'].toString();
    return [code,specialty].where((s)=>s.isNotEmpty).join(' — ');
  }
  void _resetPath() { _className=null; _streamGroup=null; _pathwayId=null; }
  void _setLevel(String v) { setState(() { _level=v; _order=v=='primary'?'primary':'secondary_general'; _resetPath(); }); }
  void _setSubsystem(String v) { setState(() { _subsystem=v; _resetPath(); }); }
  void _setOrder(String v) { setState(() { _order=v; _resetPath(); }); }
  void _setClass(String? v) { setState(() { _className=v; _streamGroup=null; _pathwayId=null; final gs=_matching.where((p)=>p['class_name']==v && (p['stream_group']??'').toString().isNotEmpty).toList(); if(gs.isEmpty){final rows=_matching.where((p)=>p['class_name']==v).toList(); if(rows.length==1)_pathwayId=rows.first['id'].toString();} }); }

  Future<void> _saveProfile(User user, {Map<String,dynamic>? metadata}) async {
    final meta=metadata ?? user.userMetadata ?? {};
    final id=(_pathwayId ?? meta['mboa_pathway_id']?.toString());
    if(id==null || id.isEmpty) return;
    await Supabase.instance.client.from('student_profiles').upsert({
      'user_id':user.id, 'full_name':_name.text.trim().isNotEmpty ? _name.text.trim() : (meta['full_name']??'Élève'),
      'pathway_id':id, 'interface_language':(metadata?['mboa_interface_language'] ?? _language).toString(),
      'updated_at':DateTime.now().toIso8601String(),
    }, onConflict:'user_id');
  }

  Future<void> _submit() async {
    final identity=_value, password=_password.text;
    if(identity.isEmpty || password.isEmpty) { setState(()=>_error='Renseigne ton identifiant et ton mot de passe.'); return; }
    if(_creating && (_name.text.trim().length<2 || _pathwayId==null)) { setState(()=>_error='Complète ton nom et tous les choix de ton parcours scolaire.'); return; }
    if(!_isEmail && !RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(identity)) { setState(()=>_error='Entre un numéro au format international, par exemple +2376XXXXXXXX.'); return; }
    setState(()=>{_busy=true;_error=null;_notice=null;});
    try {
      final auth=Supabase.instance.client.auth;
      if(_creating) {
        final response=_isEmail
          ? await auth.signUp(email:identity,password:password,data:{'full_name':_name.text.trim(),'mboa_pathway_id':_pathwayId,'mboa_interface_language':_language})
          : await auth.signUp(phone:identity,password:password,data:{'full_name':_name.text.trim(),'mboa_pathway_id':_pathwayId,'mboa_interface_language':_language});
        if(!mounted)return;
        if(response.session!=null) {
          await _saveProfile(response.user!);
          if(mounted) Navigator.of(context).pop(true);
        } else {
          setState(()=>{_notice='Compte créé. Confirme ton adresse ou ton numéro, puis connecte-toi. Ton parcours scolaire a été associé à ton inscription.';_creating=false;});
        }
      } else {
        final response=_isEmail
          ? await auth.signInWithPassword(email:identity,password:password)
          : await auth.signInWithPassword(phone:identity,password:password);
        await _saveProfile(response.user!);
        if(!mounted)return;
        Navigator.of(context).pop(true);
      }
    } on AuthException catch(e) { if(mounted)setState(()=>_error=e.message); }
      catch(e) { if(mounted)setState(()=>_error='Opération impossible. Vérifie la connexion et réessaie.'); }
    finally { if(mounted)setState(()=>_busy=false); }
  }

  Widget _drop<T>(String label,T? value,List<DropdownMenuItem<T>> items,ValueChanged<T?> changed) =>
    Padding(padding:const EdgeInsets.only(bottom:12),child:DropdownButtonFormField<T>(
      value:value, isExpanded:true, decoration:InputDecoration(labelText:label,border:const OutlineInputBorder()),
      items:items,onChanged:changed));
  @override
  Widget build(BuildContext context) {
    if(_creating) _loadPathways();
    final fr=_language=='fr';
    return Scaffold(appBar:AppBar(title:const Text('Espace élève')),body:Center(child:SingleChildScrollView(
      padding:const EdgeInsets.all(22),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),child:Column(
        crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          const Icon(Icons.school_rounded,size:58,color:Color(0xFF087A45)),
          const SizedBox(height:12),
          Text(_creating?'Créer mon compte élève':'Connexion élève',textAlign:TextAlign.center,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900)),
          const SizedBox(height:8),
          const Text('Ton compte te donnera accès à ton propre espace de classe.',textAlign:TextAlign.center),
          const SizedBox(height:20),
          if(_creating)...[
            const Text('1. Informations personnelles',style:TextStyle(fontWeight:FontWeight.bold)),
            const SizedBox(height:10),
            TextField(controller:_name,textCapitalization:TextCapitalization.words,decoration:const InputDecoration(labelText:'Nom complet',border:OutlineInputBorder())),
            const SizedBox(height:12),
            const Text('2. Mon parcours scolaire',style:TextStyle(fontWeight:FontWeight.bold)),
            const SizedBox(height:10),
            _drop<String>('Langue de l’application',_language,const [DropdownMenuItem(value:'fr',child:Text('Français')),DropdownMenuItem(value:'en',child:Text('English'))],(v)=>setState(()=>_language=v??'fr')),
            _drop<String>('Niveau d’enseignement',_level,const [DropdownMenuItem(value:'primary',child:Text('Éducation de base')),DropdownMenuItem(value:'secondary',child:Text('Enseignement secondaire'))],(v)=>_setLevel(v??'primary')),
            _drop<String>('Sous-système',_subsystem,const [DropdownMenuItem(value:'francophone',child:Text('Francophone')),DropdownMenuItem(value:'anglophone',child:Text('Anglophone'))],(v)=>_setSubsystem(v??'francophone')),
            if(_level=='secondary') _drop<String>('Type d’enseignement',_order,const [DropdownMenuItem(value:'secondary_general',child:Text('Enseignement général')),DropdownMenuItem(value:'secondary_technical',child:Text('Enseignement technique'))],(v)=>_setOrder(v??'secondary_general')),
            if(_loadingPathways) const LinearProgressIndicator(),
            _drop<String>('Ma classe',_className,_classes.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),_setClass),
            if(_className!=null && _groups.isNotEmpty)
              _drop<String>('Filière / groupe',_streamGroup,_groups.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),(v)=>setState(()=>{_streamGroup=v;final matches=_matching.where((p)=>p['class_name']==_className && p['stream_group']==v).toList();_pathwayId=matches.length==1?matches.first['id'].toString():null;})),
            if(_className!=null && _options.length>1)
              _drop<String>('Série / spécialité',_pathwayId,_options.map((p)=>DropdownMenuItem(value:p['id'].toString(),child:Text(_pathLabel(p),overflow:TextOverflow.ellipsis))).toList(),(v)=>setState(()=>_pathwayId=v)),
            if(_className!=null && _options.length==1 && _pathwayId==null) const Text('Parcours de classe sélectionné.'),
            const SizedBox(height:4),
            const Text('Les choix disponibles sont issus du catalogue actuel. Les programmes en cours de vérification ne sont pas présentés comme officiellement validés.',style:TextStyle(fontSize:12,color:Colors.black54)),
            const SizedBox(height:16),
          ],
          TextField(controller:_identity,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'E-mail ou téléphone',hintText:'nom@email.com ou +2376XXXXXXXX',border:OutlineInputBorder())),
          const SizedBox(height:12),
          TextField(controller:_password,obscureText:_obscure,decoration:InputDecoration(labelText:'Mot de passe',border:const OutlineInputBorder(),suffixIcon:IconButton(onPressed:()=>setState(()=>_obscure=!_obscure),icon:Icon(_obscure?Icons.visibility:Icons.visibility_off)))),
          if(_error!=null) Padding(padding:const EdgeInsets.only(top:12),child:Text(_error!,style:const TextStyle(color:Colors.red))),
          if(_notice!=null) Padding(padding:const EdgeInsets.only(top:12),child:Text(_notice!,style:const TextStyle(color:Color(0xFF087A45)))),
          const SizedBox(height:18),
          FilledButton(onPressed:_busy?null:_submit,child:Padding(padding:const EdgeInsets.all(13),child:_busy?const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2)):Text(_creating?'Créer mon compte':'Se connecter'))),
          TextButton(onPressed:_busy?null:()=>setState(()=>{_creating=!_creating;_error=null;_notice=null;}),child:Text(_creating?'J’ai déjà un compte':'Créer un compte élève')),
        ])))));
  }
}
