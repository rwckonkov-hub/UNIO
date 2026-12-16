import 'package:flutter/material.dart';
import 'unio_cards.dart';
import 'unio_graph.dart';
import 'message_transport.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const languages = {'ru':'Русский','en':'English','de':'Deutsch','es':'Español','fr':'Français','it':'Italiano','zh':'中文','ja':'日本語','ko':'한국어','ar':'العربية','tr':'Türkçe','pt':'Português','uk':'Українська','hi':'हिन्दी','pl':'Polski'};
String chatId(String a, String b) => ([a,b]..sort()).join('_');
bool validMessage(String s) => s.trim().isNotEmpty && s.trim().length <= 4000;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const project = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const key = String.fromEnvironment('FIREBASE_API_KEY');
  const app = String.fromEnvironment('FIREBASE_APP_ID');
  const sender = String.fromEnvironment('FIREBASE_SENDER_ID');
  if ([project,key,app,sender].any((s)=>s.isEmpty)) {
    runApp(const UnioApp(configured:false));
    return;
  }
  try {
    await Firebase.initializeApp(options: const FirebaseOptions(apiKey:key, appId:app, messagingSenderId:sender, projectId:project));
    runApp(const UnioApp(configured:true));
  } catch (_) {
    runApp(const UnioApp(configured:false));
  }
}
class UnioApp extends StatelessWidget {
  const UnioApp({super.key, required this.configured});
  final bool configured;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title:'UNIO', debugShowCheckedModeBanner:false,
    theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF8297C7)),useMaterial3:true,scaffoldBackgroundColor:const Color(0xFFF6F8FC)),
    home:configured ? StreamBuilder<User?>(stream:FirebaseAuth.instance.authStateChanges(),builder:(context,snapshot){
      if(snapshot.connectionState==ConnectionState.waiting) return const Scaffold(body:Center(child:CircularProgressIndicator()));
      return snapshot.data==null ? const LoginPage() : HomePage(user:snapshot.data!);
    }) : Scaffold(body:Builder(builder:(context)=>Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Firebase is not configured. Messaging is unavailable.'),FilledButton(onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const CardsPreview())),child:const Text('Open Cards Lab')),OutlinedButton(onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const GraphLab())),child:const Text('Open Graph Lab'))])))),
  );
}
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState()=>_LoginPageState();
}
class _LoginPageState extends State<LoginPage>{
  final email=TextEditingController(), password=TextEditingController();
  bool busy=false;
  String error='';
  Future<void> submit(bool register) async {
    if(busy)return;
    setState((){busy=true;error='';});
    try{
      if(register){await FirebaseAuth.instance.createUserWithEmailAndPassword(email:email.text.trim(),password:password.text);}
      else{await FirebaseAuth.instance.signInWithEmailAndPassword(email:email.text.trim(),password:password.text);}
    } on FirebaseAuthException catch(e){if(mounted)setState(()=>error=e.code);}
    catch(_){if(mounted)setState(()=>error='Connection failed');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override
  void dispose(){email.dispose();password.dispose();super.dispose();}
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('UNIO')),body:ListView(padding:const EdgeInsets.all(24),children:[
    const Text('Anyone. Any language.',style:TextStyle(fontSize:26,fontWeight:FontWeight.bold)),
    TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Email')),
    TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Password (6+ characters)')),
    Text(error),FilledButton(onPressed:busy?null:()=>submit(false),child:const Text('Sign in')),
    OutlinedButton(onPressed:busy?null:()=>submit(true),child:const Text('Create account')),
  ]));
}
class HomePage extends StatefulWidget{
  const HomePage({super.key,required this.user});
  final User user;
  @override
  State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage>{
  final invite=TextEditingController();
  String language='en',error='';
  bool busy=false;
  FirebaseFirestore get db=>FirebaseFirestore.instance;
  String get uid=>widget.user.uid;
  @override
  void dispose(){invite.dispose();super.dispose();}
  Future<void> saveLanguage(String value) async {
    try{await db.collection('profiles').doc(uid).set({'language':value});if(mounted)setState(()=>language=value);}
    catch(_){if(mounted)setState(()=>error='Could not save language');}
  }
  Future<void> openChat() async{
    final peer=invite.text.trim();
    if(busy||peer==uid||!RegExp(r'^[a-zA-Z0-9_-]{1,128}$').hasMatch(peer)){setState(()=>error='Enter a valid contact code');return;}
    setState((){busy=true;error='';});
    try{
      final id=chatId(uid,peer);
      final ref=db.collection('chats').doc(id);
      await db.runTransaction((tx) async{
        final doc=await tx.get(ref);
        if(!doc.exists)tx.set(ref,{'members':([uid,peer]..sort())});
      });
      if(mounted)await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>ChatPage(id:id,uid:uid)));
    }catch(_){if(mounted)setState(()=>error='Could not open chat. Check code and connection.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('UNIO'),actions:[IconButton(onPressed:()=>FirebaseAuth.instance.signOut(),icon:const Icon(Icons.logout))]),body:ListView(padding:const EdgeInsets.all(16),children:[
    StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(stream:db.collection('profiles').doc(uid).snapshots(),builder:(context,snapshot){
      final stored=snapshot.data?.data()?['language'];
      return DropdownButton<String>(value:languages.containsKey(stored)?stored as String:language,items:languages.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v){if(v!=null)saveLanguage(v);});
    }),
    OutlinedButton(onPressed:() async{await Clipboard.setData(ClipboardData(text:uid));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Contact code copied')));},child:const Text('Copy my invitation code')),
    TextField(controller:invite,decoration:const InputDecoration(labelText:'Contact invitation code')),
    FilledButton(onPressed:busy?null:openChat,child:const Text('Open chat')),
    Text(error),
    OutlinedButton(onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const GraphLab())),child:const Text('Graph Lab • fictional contacts')),
    const Text('Chats'),
    StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:db.collection('chats').where('members',arrayContains:uid).snapshots(),builder:(context,snapshot){
      if(snapshot.hasError)return const Text('Unable to load chats');
      return Column(children:(snapshot.data?.docs??[]).map((doc){
        final members=List<String>.from(doc.data()['members'] as List);
        final peer=members.firstWhere((m)=>m!=uid,orElse:()=>'?');
        return ListTile(title:Text(peer),onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>ChatPage(id:doc.id,uid:uid))));
      }).toList());
    }),
  ]));
}
class FirestoreMessageTransport implements MessageTransport {
  FirestoreMessageTransport(this.messages);
  final CollectionReference<Map<String,dynamic>> messages;
  @override
  Future<void> submit(MessageEnvelope message) => messages.doc(message.id).set({
    'sender':message.sender,'text':message.text,'createdAt':FieldValue.serverTimestamp(),
  });
}
class ChatPage extends StatefulWidget{
  const ChatPage({super.key,required this.id,required this.uid});
  final String id,uid;
  @override
  State<ChatPage> createState()=>_ChatPageState();
}
class _ChatPageState extends State<ChatPage>{
  final input=TextEditingController();
  bool busy=false;
  CollectionReference<Map<String,dynamic>> get messages=>FirebaseFirestore.instance.collection('chats').doc(widget.id).collection('messages');
  @override
  void dispose(){input.dispose();super.dispose();}
  Future<void> send() async{
    final text=input.text.trim();
    if(busy||!validMessage(text))return;
    setState(()=>busy=true);
    try{await FirestoreMessageTransport(messages).submit(MessageEnvelope(id:messages.doc().id,sender:widget.uid,text:text));if(mounted&&input.text.trim()==text)input.clear();}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Message not sent')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Chat • Alpha')),body:SafeArea(child:Column(children:[
    const Padding(padding:EdgeInsets.all(8),child:Text('Engineering alpha: messages are NOT end-to-end encrypted. Use test data only.',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold))),
    const Text('Original messages only • Translation coming next'),
    if(busy) const LinearProgressIndicator(),
    TextButton(onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const CardsPreview())),child:const Text('Cards Lab • local preview')),
    Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:messages.orderBy('createdAt',descending:true).limit(100).snapshots(includeMetadataChanges:true),builder:(context,snapshot){
      if(snapshot.hasError)return const Center(child:Text('Unable to load messages'));
      final docs=snapshot.data?.docs??[];
      return ListView.builder(reverse:true,itemCount:docs.length,itemBuilder:(context,i){
        final doc=docs[i];
        final data=doc.data();
        final own=data['sender']==widget.uid;
        return Align(alignment:own?Alignment.centerRight:Alignment.centerLeft,child:Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.end,children:[
          Text(data['text'] as String),
          if(own) Text(doc.metadata.hasPendingWrites?'Pending sync':doc.metadata.isFromCache?'Cached • sync unverified':'Accepted by server',style:Theme.of(context).textTheme.labelSmall),
        ]))));

      });
    })),
    Row(children:[Expanded(child:TextField(controller:input,maxLength:4000,decoration:const InputDecoration(hintText:'Message'))),IconButton(onPressed:busy?null:send,icon:const Icon(Icons.send))]),
  ])));
}
