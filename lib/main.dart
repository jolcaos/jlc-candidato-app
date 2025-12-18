import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'demo_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool firebaseOk = false;
  try {
    if (DefaultFirebaseOptions.isConfigured) {
      await Firebase.initializeApp();
      firebaseOk = true;
    }
  } catch (e) {
    print('Firebase not initialized: $e');
  }
  runApp(JLCApp(firebaseEnabled: firebaseOk));
}

class JLCApp extends StatelessWidget {
  final bool firebaseEnabled;
  JLCApp({required this.firebaseEnabled});
  @override
  Widget build(BuildContext context) {
    final primary = MaterialColor(0xFF007BFF, {
      50: Color(0xFFE6F0FF),
      100: Color(0xFFCFE6FF),
      200: Color(0xFF9FD0FF),
      300: Color(0xFF6FB9FF),
      400: Color(0xFF3FA2FF),
      500: Color(0xFF007BFF),
      600: Color(0xFF006FE6),
      700: Color(0xFF0060CC),
      800: Color(0xFF0052B3),
      900: Color(0xFF003D80),
    });
    return MaterialApp(
      title: 'José Luis Cardona',
      theme: ThemeData(primarySwatch: primary),
      home: SplashScreen(next: () => RegisterScreen(firebaseEnabled: firebaseEnabled)),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SplashScreen extends StatefulWidget {
  final VoidCallback next;
  SplashScreen({required this.next});
  @override State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {
  @override void initState(){ super.initState(); Timer(Duration(seconds:2), widget.next); }
  @override Widget build(BuildContext context){
    return Scaffold(backgroundColor: Color(0xFF007BFF), body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Image.asset('assets/images/splash_logo.png', width:120,height:120),
      SizedBox(height:12),
      Text('JC', style: TextStyle(color: Colors.white,fontSize:36,fontWeight: FontWeight.bold)),
      SizedBox(height:6),
      Text('Un futuro para todos', style: TextStyle(color: Colors.white70)),
    ])));
  }
}

class RegisterScreen extends StatefulWidget {
  final bool firebaseEnabled;
  RegisterScreen({required this.firebaseEnabled});
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}
class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtr = TextEditingController();
  final _emailCtr = TextEditingController();
  bool _loading = false;

  Future<void> _register() async {
    final name = _nameCtr.text.trim();
    final email = _emailCtr.text.trim();
    if (name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nombre y correo obligatorios')));
      return;
    }
    setState(() => _loading = true);
    try {
      if (widget.firebaseEnabled) {
        await FirebaseFirestore.instance.collection('voluntarios').add({'nombre': name, 'email': email, 'createdAt': FieldValue.serverTimestamp()});
      } else {
        await DemoService.addVol({'nombre': name, 'email': email});
      }
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=> ChatScreen(name: name, email: email, firebaseEnabled: widget.firebaseEnabled)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al registrar: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override Widget build(BuildContext context){
    return Scaffold(appBar: AppBar(title: Text('Registro voluntario')), body: Padding(padding: EdgeInsets.all(16), child: Column(children: [
      Image.asset('assets/images/logo.png', width:100, height:100),
      SizedBox(height:12),
      Text('José Luis Cardona', style: TextStyle(fontSize:20, fontWeight: FontWeight.bold)),
      SizedBox(height:4),
      Text('Un futuro para todos • Movimiento Ciudadano'),
      SizedBox(height:16),
      TextField(controller: _nameCtr, decoration: InputDecoration(labelText: 'Nombre completo')),
      TextField(controller: _emailCtr, decoration: InputDecoration(labelText: 'Correo electrónico')),
      SizedBox(height:12),
      ElevatedButton(onPressed: _loading?null:_register, child: _loading?CircularProgressIndicator(color: Colors.white):Text('Unirme')),
      SizedBox(height:8),
      TextButton.icon(onPressed: () async { final url = Uri.parse('https://wa.me/573236969556'); if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication); }, icon: Icon(Icons.whatsapp), label: Text('Hablar con el equipo de campaña')),
    ])));
  }
}

class ChatScreen extends StatefulWidget {
  final String name; final String email; final bool firebaseEnabled;
  ChatScreen({required this.name, required this.email, required this.firebaseEnabled});
  @override State<ChatScreen> createState() => _ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  List<Map<String,dynamic>> _messages = [];

  @override void initState(){
    super.initState();
    if (!widget.firebaseEnabled) {
      setState(()=> _messages = DemoService.getMsgs());
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final msg = {'text': text, 'sender': widget.name};
    try {
      if (widget.firebaseEnabled) {
        await FirebaseFirestore.instance.collection('mensajes').add({'text': text, 'sender': widget.name, 'createdAt': FieldValue.serverTimestamp()});
      } else {
        await DemoService.addMsg({'text': text, 'sender': widget.name});
        setState(()=> _messages = DemoService.getMsgs());
      }
      _controller.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al enviar: $e')));
    }
  }

  @override Widget build(BuildContext context){
    return Scaffold(appBar: AppBar(title: Text('Chat de Voluntarios')), drawer: Drawer(child: Column(children: [
      UserAccountsDrawerHeader(accountName: Text('José Luis Cardona'), accountEmail: Text('Movimiento Ciudadano • Todo del 5'), currentAccountPicture: CircleAvatar(backgroundImage: AssetImage('assets/images/logo.png')), decoration: BoxDecoration(color: Theme.of(context).primaryColor)),
      ListTile(leading: Icon(Icons.home), title: Text('Inicio'), onTap: ()=> Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=> RegisterScreen(firebaseEnabled: widget.firebaseEnabled)))),
      ListTile(leading: Icon(Icons.info), title: Text('Movimiento'), onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (_)=> MovementPage()))),
      ListTile(leading: Icon(Icons.contact_page), title: Text('Contacto'), onTap: ()=> Navigator.of(context).push(MaterialPageRoute(builder: (_)=> ContactPage()))),
    ])), body: Column(children: [
      Expanded(child: widget.firebaseEnabled ? StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('mensajes').orderBy('createdAt', descending: true).limit(200).snapshots(), builder: (ctx,snap){ if (!snap.hasData) return Center(child: CircularProgressIndicator()); final docs = snap.data!.docs; return ListView.builder(reverse: true, itemCount: docs.length, itemBuilder: (ctx,i){ final d = docs[i].data() as Map<String,dynamic>; return ListTile(title: Text(d['sender'] ?? 'Anon'), subtitle: Text(d['text'] ?? '')); }); }) : ListView.builder(reverse: true, itemCount: _messages.length, itemBuilder: (ctx,i){ final m = _messages[i]; return ListTile(title: Text(m['sender'] ?? 'Anon'), subtitle: Text(m['text'] ?? '')); })),
      Divider(height:1),
      Padding(padding: EdgeInsets.all(8), child: Row(children: [ Expanded(child: TextField(controller: _controller, decoration: InputDecoration(hintText:'Escribe un mensaje...'))), IconButton(icon: Icon(Icons.send), onPressed: _send) ]))
    ]), bottomNavigationBar: BottomAppBar(child: Padding(padding: EdgeInsets.all(8), child: Row(children: [ Expanded(child: Text('💙 Apoya la campaña — Un futuro para todos')), ElevatedButton.icon(icon: Icon(Icons.qr_code), label: Text('Donar con Nequi'), onPressed: ()=> showDialog(context: context, builder: (_)=> QRDialog())) ]))));
  }
}

class MovementPage extends StatelessWidget { @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Movimiento')), body: Center(child: Text('Movimiento Ciudadano • Todo del 5'))); }
class ContactPage extends StatelessWidget { @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Contacto')), body: ListView(padding: EdgeInsets.all(12), children: [ ListTile(leading: Icon(Icons.email), title: Text('contacto@campana.jlc')), ListTile(leading: Icon(Icons.phone), title: Text('+57 323 696 9556')) ])); }
class QRDialog extends StatelessWidget { @override Widget build(BuildContext context) { return Dialog(child: Padding(padding: EdgeInsets.all(12), child: Column(mainAxisSize: MainAxisSize.min, children: [ Text('Donar con Nequi', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height:8), Image.asset('assets/images/nequi_qr.png', width:260, height:260), SizedBox(height:8), Text('Escanea este código con Nequi para apoyar la campaña') ]))); } }