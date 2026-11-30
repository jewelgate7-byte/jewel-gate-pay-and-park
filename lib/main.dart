import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:intl/intl.dart';
import 'package:telephony/telephony.dart';

const mobile='9585322668', whatsapp='9388962660';
final Telephony sms = Telephony.instance;

Future<bool> sendCustomerSms(String phone, String message) async {
  try {
    final granted = await sms.requestPhoneAndSmsPermissions ?? false;
    if (!granted) return false;
    await sms.sendSms(to: phone, message: message);
    return true;
  } catch (_) {
    return false;
  }
}
Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); await ParkingDb.instance.database; runApp(const JewelGateApp()); }

class ParkingDb {
  ParkingDb._(); static final instance=ParkingDb._(); Database? _db;
  Future<Database> get database async {
    if(_db!=null) return _db!;
    final dir=await getDatabasesPath();
    _db=await openDatabase(p.join(dir,'jewel_gate.db'),version:1,onCreate:(db,v) async {
      await db.execute("CREATE TABLE parking(id INTEGER PRIMARY KEY AUTOINCREMENT,ticket TEXT,vehicle TEXT,phone TEXT,smsConsent INTEGER,type TEXT,entry TEXT,exit TEXT,amount REAL,payment TEXT,status TEXT)");
    }); return _db!;
  }
  Future<int> add(Map<String,Object?> row) async => (await database).insert('parking',row);
  Future<List<Map<String,Object?>>> active() async => (await database).query('parking',where:'status=?',whereArgs:['IN']);
  Future<List<Map<String,Object?>>> all() async => (await database).query('parking',orderBy:'id DESC');
  Future<void> close(int id,String exit,double amount,String payment) async {
    await (await database).update('parking',{'exit':exit,'amount':amount,'payment':payment,'status':'OUT'},where:'id=?',whereArgs:[id]);
  }
}
class JewelGateApp extends StatelessWidget {
 const JewelGateApp({super.key});
 @override Widget build(BuildContext c)=>MaterialApp(debugShowCheckedModeBanner:false,title:'JEWEL GATE Pay & Park',theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff102d69)),useMaterial3:true),home:const LoginPage());
}
class BrandHeader extends StatelessWidget {
 const BrandHeader({super.key});
 @override Widget build(BuildContext c)=>Column(children:[
 const Icon(Icons.local_parking,size:66,color:Color(0xff102d69)),
 const Text('JEWEL GATE',style:TextStyle(fontSize:29,fontWeight:FontWeight.w900,color:Color(0xff102d69))),
 Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:5),decoration:BoxDecoration(color:const Color(0xff102d69),borderRadius:BorderRadius.circular(8)),child:const Text('Pay & Park',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold))),
 const SizedBox(height:8),const Text('Mob: 9585322668  |  WhatsApp: 9388962660',style:TextStyle(fontSize:12))
 ]);
}
class LoginPage extends StatefulWidget { const LoginPage({super.key}); @override State<LoginPage> createState()=>_LoginPageState(); }
class _LoginPageState extends State<LoginPage>{
 final u=TextEditingController(),pw=TextEditingController(); String error='';
 void login(){final a=u.text.trim().toLowerCase(),b=pw.text;if((a=='admin'&&b=='admin123')||(a=='staff'&&b=='staff123')){Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>HomePage(admin:a=='admin')));}else{setState(()=>error='Incorrect demo login details');}}
 @override Widget build(BuildContext c)=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const BrandHeader(),const SizedBox(height:28),TextField(controller:u,decoration:const InputDecoration(labelText:'Username',border:OutlineInputBorder())),const SizedBox(height:12),TextField(controller:pw,obscureText:true,decoration:const InputDecoration(labelText:'Password',border:OutlineInputBorder())),if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),const SizedBox(height:16),FilledButton(onPressed:login,child:const Text('LOGIN')),const SizedBox(height:12),const Text('Demo Admin: admin / admin123\nDemo Staff: staff / staff123',textAlign:TextAlign.center)]))));
}
class HomePage extends StatefulWidget {final bool admin; const HomePage({super.key,required this.admin}); @override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage>{
 int tab=0; double carRate=60,bikeRate=30,bikeDaily=0;
 @override Widget build(BuildContext c){
 final pages=<Widget>[Dashboard(admin:widget.admin),const EntryPage(),ActivePage(car:carRate,bike:bikeRate,daily:bikeDaily),const HistoryPage(),if(widget.admin)RatesPage(car:carRate,bike:bikeRate,daily:bikeDaily,onSave:(a,b,d)=>setState(() { carRate=a; bikeRate=b; bikeDaily=d; }))];
 final names=['Home','Entry','Exit','History',if(widget.admin)'Rates'];
 return Scaffold(appBar:AppBar(title:const Text('JEWEL GATE Pay & Park'),actions:[IconButton(onPressed:()=>Navigator.pushReplacement(c,MaterialPageRoute(builder:(_)=>const LoginPage())),icon:const Icon(Icons.logout))]),body:pages[tab],bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:[const NavigationDestination(icon:Icon(Icons.dashboard),label:'Home'),const NavigationDestination(icon:Icon(Icons.login),label:'Entry'),const NavigationDestination(icon:Icon(Icons.logout),label:'Exit'),const NavigationDestination(icon:Icon(Icons.receipt_long),label:'History'),if(widget.admin)const NavigationDestination(icon:Icon(Icons.settings),label:'Rates')]));
 }
}
class Dashboard extends StatelessWidget {final bool admin; const Dashboard({super.key,required this.admin});
 @override Widget build(BuildContext c)=>FutureBuilder<List<Map<String,Object?>>>(future:ParkingDb.instance.all(),builder:(c,s){final r=s.data??[];final total=r.where((x)=>x['status']=='OUT').fold<double>(0,(a,x)=>a+((x['amount'] as num?)?.toDouble()??0));return ListView(padding:const EdgeInsets.all(18),children:[const BrandHeader(),const SizedBox(height:24),Text('Active vehicles: ${r.where((x)=>x['status']=='IN').length}',style:Theme.of(c).textTheme.titleLarge),Text('Total collection: ₹${total.toStringAsFixed(0)}',style:Theme.of(c).textTheme.titleLarge),Text(admin?'Admin dashboard':'Staff dashboard')]);});
}
class EntryPage extends StatefulWidget {const EntryPage({super.key}); @override State<EntryPage> createState()=>_EntryPageState();}
class _EntryPageState extends State<EntryPage>{
 final v=TextEditingController(), customerPhone=TextEditingController();String type='Car';bool smsConsent=false;
 Future<void> save() async {if(v.text.trim().isEmpty)return;final phone=customerPhone.text.replaceAll(RegExp(r'[^0-9+]'),'');if(phone.length<10){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter a valid customer mobile number')));return;}if(!smsConsent){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Please get customer consent for SMS')));return;}final n=DateTime.now();final t='JG${n.millisecondsSinceEpoch.toString().substring(7)}';await ParkingDb.instance.add({'ticket':t,'vehicle':v.text.trim().toUpperCase(),'phone':phone,'smsConsent':1,'type':type,'entry':n.toIso8601String(),'exit':null,'amount':null,'payment':null,'status':'IN'});if(!mounted)return;
 final message='JEWEL GATE Pay & Park: Vehicle ${v.text.trim().toUpperCase()} (${type}) entry confirmed. Ticket: $t. Entry: ${DateFormat('dd-MM-yyyy hh:mm a').format(n)}. Thank you!';
 final sent=await sendCustomerSms(phone,message);
 v.clear();customerPhone.clear();setState(()=>smsConsent=false);
 ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(sent?'Entry saved. SMS sent • Ticket $t':'Entry saved. SMS permission/send failed; please check SIM and SMS permission.')));
 setState((){});}
 @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(18),children:[const Text('Vehicle Entry',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),TextField(controller:v,textCapitalization:TextCapitalization.characters,decoration:const InputDecoration(labelText:'Vehicle number',hintText:'TN 00 AB 1234',border:OutlineInputBorder())),
 const SizedBox(height:14),
 TextField(controller:customerPhone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Customer mobile number',hintText:'10-digit mobile number',border:OutlineInputBorder())),
 CheckboxListTile(contentPadding:EdgeInsets.zero,value:smsConsent,onChanged:(x)=>setState(()=>smsConsent=x??false),title:const Text('Customer agrees to receive entry and exit SMS')),
 const SizedBox(height:14),DropdownButtonFormField(value:type,items:const [DropdownMenuItem(value:'Car',child:Text('Car')),DropdownMenuItem(value:'Bike',child:Text('Bike'))],onChanged:(x)=>setState(()=>type=x!),decoration:const InputDecoration(labelText:'Vehicle type',border:OutlineInputBorder())),const SizedBox(height:18),FilledButton.icon(onPressed:save,icon:const Icon(Icons.confirmation_number),label:const Text('Save Entry & Create Ticket'))]);
}
class ActivePage extends StatefulWidget {final double car,bike,daily;const ActivePage({super.key,required this.car,required this.bike,required this.daily});@override State<ActivePage> createState()=>_ActivePageState();}
class _ActivePageState extends State<ActivePage>{
 double charge(Map<String,Object?> r,DateTime now){final start=DateTime.parse(r['entry'] as String);final mins=now.difference(start).inMinutes;final hrs=(mins/60).ceil().clamp(1,999999);final days=(mins/1440).ceil().clamp(1,999999);if(r['type']=='Car')return days*widget.car;if(widget.daily>0&&mins>=1440){final full=mins~/1440,rem=mins%1440;return full*widget.daily+(rem>0?(rem/60).ceil()*widget.bike:0);}return hrs*widget.bike;}
 Future<void> exit(Map<String,Object?> r) async {final now=DateTime.now(),amount=charge(r,DateTime.now());final method=await showDialog<String>(context:context,builder:(c)=>AlertDialog(title:Text('Collect ₹${amount.toStringAsFixed(0)}'),content:const Text('Choose payment method'),actions:[TextButton(onPressed:()=>Navigator.pop(c,'Cash'),child:const Text('Cash')),FilledButton(onPressed:()=>Navigator.pop(c,'UPI'),child:const Text('UPI'))]));if(method==null)return;await ParkingDb.instance.close(r['id'] as int,now.toIso8601String(),amount,method);
 final phone=(r['phone']??'').toString();
 bool smsSent=false;
 if(phone.isNotEmpty && (r['smsConsent']==1 || r['smsConsent']==true)){
   final entry=DateTime.parse(r['entry'] as String);
   final duration=now.difference(entry);
   final dur='${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
   final msg='JEWEL GATE Pay & Park: Parking completed. Ticket ${r['ticket']}; Vehicle ${r['vehicle']}; Duration $dur; Fee Rs.${amount.toStringAsFixed(0)}; Payment $method. Thank you! Mob $mobile WhatsApp $whatsapp';
   smsSent=await sendCustomerSms(phone,msg);
 }
 if(!mounted)return;await showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('JEWEL GATE • Receipt'),content:Text('Ticket: ${r['ticket']}\nVehicle: ${r['vehicle']}\nEntry: ${DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.parse(r['entry'] as String))}\nExit: ${DateFormat('dd-MM-yyyy hh:mm a').format(now)}\nAmount: ₹${amount.toStringAsFixed(0)}\nPayment: $method\n\nMob: $mobile\nWhatsApp: $whatsapp\nThank you for parking with us!'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Close'))]));setState((){});}
 @override Widget build(BuildContext c)=>FutureBuilder<List<Map<String,Object?>>>(future:ParkingDb.instance.active(),builder:(c,s){final rows=s.data??[];return ListView(padding:const EdgeInsets.all(12),children:[const Text('Vehicle Exit',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),if(rows.isEmpty)const Text('No vehicles currently parked'),...rows.map((r){final d=DateTime.parse(r['entry'] as String);return Card(child:ListTile(title:Text('${r['vehicle']} • ${r['type']}'),subtitle:Text('Ticket ${r['ticket']} • ${DateFormat('dd-MM-yyyy hh:mm a').format(d)}'),trailing:FilledButton(onPressed:()=>exit(r),child:const Text('Exit'))));})]);});
}
class HistoryPage extends StatelessWidget {const HistoryPage({super.key});@override Widget build(BuildContext c)=>FutureBuilder<List<Map<String,Object?>>>(future:ParkingDb.instance.all(),builder:(c,s){final r=s.data??[];return ListView(padding:const EdgeInsets.all(12),children:[const Text('Parking History',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),...r.map((x)=>Card(child:ListTile(title:Text('${x['vehicle']} • ${x['type']}'),subtitle:Text('Ticket ${x['ticket']} • ${x['status']} • ${x['payment']??'Not paid'}'),trailing:Text(x['amount']==null?'—':'₹${(x['amount'] as num).toStringAsFixed(0)}'))))]);});}
class RatesPage extends StatefulWidget {final double car,bike,daily;final void Function(double,double,double) onSave;const RatesPage({super.key,required this.car,required this.bike,required this.daily,required this.onSave});@override State<RatesPage> createState()=>_RatesPageState();}
class _RatesPageState extends State<RatesPage>{late final c=TextEditingController(text:widget.car.toStringAsFixed(0));late final b=TextEditingController(text:widget.bike.toStringAsFixed(0));late final d=TextEditingController(text:widget.daily.toStringAsFixed(0));Widget field(String label,TextEditingController x)=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:x,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:label,border:const OutlineInputBorder())));@override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(18),children:[const Text('Admin Rate Settings',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),const Text('Daily = 24 hours from entry. Bike hourly: every hour or part thereof.'),const SizedBox(height:14),field('Car rate per 24 hours (₹)',this.c),field('Bike rate per hour (₹)',b),field('Optional bike rate per 24 hours (₹)',d),FilledButton(onPressed:(){widget.onSave(double.tryParse(c.text)??60,double.tryParse(b.text)??30,double.tryParse(d.text)??0);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Rates updated for this session')));},child:const Text('Save Rates'))]);}
