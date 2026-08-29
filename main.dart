import 'package:flutter/material.dart';
import 'api.dart';

void main()=>runApp(const ManaApp());

class ManaApp extends StatelessWidget{
 const ManaApp({super.key});
 Widget build(BuildContext c)=>MaterialApp(
  debugShowCheckedModeBanner:false,title:'Mana AI Video',
  theme:ThemeData(brightness:Brightness.dark,useMaterial3:true,
   colorScheme:ColorScheme.fromSeed(seedColor:Colors.deepPurple,brightness:Brightness.dark)),
  home:const Login());
}

class Login extends StatefulWidget{const Login({super.key});State<Login> createState()=>_LoginState();}
class _LoginState extends State<Login>{
 final e=TextEditingController(),p=TextEditingController(); bool signup=false,busy=false;
 Future<void> go() async{
  setState(()=>busy=true);
  try{
   final r=await Api.post(signup?'/api/signup':'/api/login',{'email':e.text.trim(),'password':p.text});
   Api.token=r['token']; if(mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const Home()));
  }catch(x){if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$x')));}
  setState(()=>busy=false);
 }
 Widget build(BuildContext c)=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(
  mainAxisSize:MainAxisSize.min,children:[
   const Icon(Icons.auto_awesome,size:70),const SizedBox(height:12),
   const Text('Mana AI Video',style:TextStyle(fontSize:30,fontWeight:FontWeight.bold)),
   const SizedBox(height:25),
   TextField(controller:e,decoration:const InputDecoration(labelText:'Email')),
   const SizedBox(height:12),TextField(controller:p,obscureText:true,decoration:const InputDecoration(labelText:'Password')),
   const SizedBox(height:20),FilledButton(onPressed:busy?null:go,child:Text(signup?'CREATE ACCOUNT':'LOGIN')),
   TextButton(onPressed:()=>setState(()=>signup=!signup),child:Text(signup?'Already have an account? Login':'Create new account'))
 ])));
}

class Home extends StatefulWidget{const Home({super.key});State<Home> createState()=>_HomeState();}
class _HomeState extends State<Home>{
 final t=TextEditingController(); String cat='Story',style='Cinematic',voice='Telugu Female',info='';
 int credits=0;
 @override void initState(){super.initState();load();}
 Future<void> load()async{try{final r=await Api.get('/api/me',auth:true);setState(()=>credits=r['credits']);}catch(_){}} 
 Future<void> gen()async{
  if(t.text.trim().isEmpty)return;
  setState(()=>info='Creating your video…');
  try{final r=await Api.post('/api/generate',{'prompt':t.text,'category':cat,'style':style,'voice':voice},auth:true);
   setState(()=>info='Job ${r['video_id']} queued • 10 credits used');load();
  }catch(x){setState(()=>info='$x');}
 }
 Future<void> history()async{
  try{final r=await Api.get('/api/videos',auth:true); if(!mounted)return;
   showModalBottomSheet(context:context,builder:(_)=>ListView(padding:const EdgeInsets.all(18),
    children:[const Text('My Videos',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
     ...List<Widget>.from((r as List).map((v)=>ListTile(title:Text(v['prompt']),subtitle:Text(v['status']))))]));
  }catch(x){setState(()=>info='$x');}
 }
 Widget dd(String l,String v,List<String> a,ValueChanged<String?> f)=>DropdownButtonFormField<String>(
  value:v,decoration:InputDecoration(labelText:l,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16))),
  items:a.map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:f);
 Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('🎬 Mana AI Video'),actions:[
  Padding(padding:const EdgeInsets.symmetric(horizontal:12),child:Center(child:Text('🪙 $credits'))),
  IconButton(onPressed:history,icon:const Icon(Icons.video_library))
 ],body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('Create Any Video',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),
  const SizedBox(height:8),const Text('Stories • Comedy • Education • News • Music • Business • Cartoon'),
  const SizedBox(height:18),TextField(controller:t,minLines:6,maxLines:9,decoration:InputDecoration(
   labelText:'Telugu / English script',hintText:'మీ idea ఇక్కడ రాయండి…',border:OutlineInputBorder(borderRadius:BorderRadius.circular(18)))),
  const SizedBox(height:12),dd('Category',cat,['Story','Comedy','Education','News','Music','Business','Family','Cartoon','Shorts'],(v)=>setState(()=>cat=v!)),
  const SizedBox(height:10),dd('Style',style,['Cinematic','Realistic','Cartoon','3D Animation'],(v)=>setState(()=>style=v!)),
  const SizedBox(height:10),dd('Voice',voice,['Telugu Female','Telugu Male','English Female','English Male'],(v)=>setState(()=>voice=v!)),
  const SizedBox(height:18),FilledButton.icon(onPressed:gen,icon:const Icon(Icons.movie_creation),label:const Text('GENERATE VIDEO')),
  if(info.isNotEmpty)Padding(padding:const EdgeInsets.only(top:18),child:Text(info))
 ]));
}
