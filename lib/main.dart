import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const ink = Color(0xFF071713);
const panel = Color(0xFF10251F);
const mint = Color(0xFFB8E7A2);
const cream = Color(0xFFF1E7D2);

void main() => runApp(const MemoryTreeApp());

class MemoryTreeApp extends StatelessWidget {
  const MemoryTreeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Memory Tree', debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: ink,
      colorScheme: const ColorScheme.dark(primary: mint, secondary: Color(0xFFD6A65D), surface: panel),
      textTheme: ThemeData.dark().textTheme.apply(bodyColor: cream, displayColor: cream),
    ),
    home: const TreeHome(),
  );
}

class Person {
  Person({required this.id, required this.name, required this.group, required this.place, required this.year, this.role = 'Friend', List<Memory>? memories}) : memories = memories ?? [];
  final String id; String name; String group; String place; String year; String role; List<Memory> memories;
  Map<String,dynamic> toJson() => {'id':id,'name':name,'group':group,'place':place,'year':year,'role':role,'memories':memories.map((m)=>m.toJson()).toList()};
  factory Person.fromJson(Map<String,dynamic> j) => Person(id:j['id'],name:j['name'],group:j['group'],place:j['place'],year:j['year'],role:j['role']??'Friend',memories:(j['memories'] as List? ?? []).map((e)=>Memory.fromJson(e)).toList());
}
class Memory {
  Memory(this.title,this.date,this.note);
  String title,date,note;
  Map<String,dynamic> toJson()=>{'title':title,'date':date,'note':note};
  factory Memory.fromJson(Map<String,dynamic> j)=>Memory(j['title']??'',j['date']??'',j['note']??'');
}

class TreeHome extends StatefulWidget { const TreeHome({super.key}); @override State<TreeHome> createState()=>_TreeHomeState(); }
class _TreeHomeState extends State<TreeHome> {
  final search = TextEditingController();
  List<Person> people = [
    Person(id:'1',name:'Aarav',group:'School',place:'Bhiwandi',year:'2014',role:'School friend',memories:[Memory('First meeting','12 Jul 2014','Met on the first day at school. We sat on the same bench.'),Memory('Republic Day practice','26 Jan 2016','Practised together for the school celebration.')]),
    Person(id:'2',name:'Sana',group:'School',place:'Bhiwandi',year:'2014'),
    Person(id:'3',name:'Kabir',group:'School',place:'Bhiwandi',year:'2015'),
    Person(id:'4',name:'Riya',group:'School',place:'Bhiwandi',year:'2015'),
    Person(id:'5',name:'Papa',group:'Family',place:'Home',year:'2008',role:'Family'),
    Person(id:'6',name:'Mummy',group:'Family',place:'Home',year:'2008',role:'Family'),
    Person(id:'7',name:'Didi',group:'Family',place:'Home',year:'2008',role:'Family'),
    Person(id:'8',name:'Dev',group:'Coaching',place:'Town',year:'2018'),
    Person(id:'9',name:'Nikita',group:'Coaching',place:'Town',year:'2019'),
    Person(id:'10',name:'Aditya',group:'College',place:'College',year:'2023'),
    Person(id:'11',name:'Rohan',group:'College',place:'College',year:'2023'),
    Person(id:'12',name:'Sameer',group:'Friends',place:'Bhiwandi',year:'2016'),
  ];
  @override void initState(){super.initState();_load();}
  Future<void> _load() async { final p=await SharedPreferences.getInstance(); final raw=p.getString('memory_tree_people'); if(raw!=null){try{people=(jsonDecode(raw) as List).map((e)=>Person.fromJson(e)).toList();}catch(_){}} if(mounted)setState((){}); }
  Future<void> _save() async {final p=await SharedPreferences.getInstance();await p.setString('memory_tree_people',jsonEncode(people.map((e)=>e.toJson()).toList()));}
  List<Person> get visible {final q=search.text.trim().toLowerCase();return q.isEmpty?people:people.where((p)=>' ${p.name} ${p.group} ${p.place} ${p.year}'.toLowerCase().contains(q)).toList();}
  int get memoryCount=>people.fold(0,(n,p)=>n+p.memories.length);
  Color groupColor(String g)=>switch(g){'Family'=>const Color(0xFFD59A54),'School'=>const Color(0xFF76B7D9),'Coaching'=>const Color(0xFFE4B65E),'College'=>const Color(0xFFA99AD8),_=>const Color(0xFF83B99A)};
  Future<void> addPerson() async {
    final name=TextEditingController(), place=TextEditingController(), year=TextEditingController(text:'2026');
    String group='Friends';
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(backgroundColor:panel,title:const Text('Add a person'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      _field(name,'Person name'),const SizedBox(height:10),DropdownButtonFormField<String>(value:group,dropdownColor:panel,decoration:const InputDecoration(labelText:'Branch / group'),items:['Family','School','Coaching','College','Friends'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>setD(()=>group=v??'Friends')),const SizedBox(height:10),_field(place,'Place'),const SizedBox(height:10),_field(year,'Year',keyboard:TextInputType.number),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Add leaf'))])));
    if(ok==true&&name.text.trim().isNotEmpty){setState(()=>people.add(Person(id:DateTime.now().microsecondsSinceEpoch.toString(),name:name.text.trim(),group:group,place:place.text.trim(),year:year.text.trim())));await _save();}
  }
  static Widget _field(TextEditingController c,String label,{TextInputType? keyboard})=>TextField(controller:c,keyboardType:keyboard,decoration:InputDecoration(labelText:label));
  void openPerson(Person p){showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(ctx)=>PersonSheet(person:p,onChanged:()async{setState((){});await _save();}));}
  @override Widget build(BuildContext context){
    final groups=['Family','School','Coaching','College','Friends'];
    return Scaffold(body:SafeArea(child:Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(18,12,18,8),child:Row(children:[
        Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xFF18372B),borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.nature, color:mint)),
        const SizedBox(width:11),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Memory Tree',style:TextStyle(fontFamily:'serif',fontSize:25,fontWeight:FontWeight.w700)),Text('Every person leaves a story',style:TextStyle(color:Color(0xFF9FB9A8),fontSize:12))])),
        IconButton(onPressed:()=>showAboutDialog(context:context,applicationName:'Memory Tree',applicationVersion:'1.0.0',children:[const Text('A personal, growing tree for people and memories.')]),icon:const Icon(Icons.more_horiz))
      ])),
      Padding(padding:const EdgeInsets.symmetric(horizontal:18,vertical:8),child:Row(children:[
        _stat(Icons.people_alt_outlined,people.length.toString(),'People'),const SizedBox(width:10),_stat(Icons.auto_stories_outlined,memoryCount.toString(),'Memories')
      ])),
      Padding(padding:const EdgeInsets.fromLTRB(18,5,18,8),child:TextField(controller:search,onChanged:(_)=>setState((){}),decoration:InputDecoration(hintText:'Search person, place, year…',prefixIcon:const Icon(Icons.search),suffixIcon:IconButton(onPressed:(){search.clear();setState((){});},icon:const Icon(Icons.tune)),filled:true,fillColor:panel,border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide.none)))),
      Expanded(child:LayoutBuilder(builder:(ctx,c){
        final filtered=visible;
        return InteractiveViewer(minScale:.65,maxScale:2.5,constrained:false,boundaryMargin:const EdgeInsets.all(180),child:SizedBox(width:650,height:820,child:Stack(children:[
          Positioned.fill(child:CustomPaint(painter:TreePainter())),
          Positioned(left:250,top:680,child:Container(padding:const EdgeInsets.symmetric(horizontal:22,vertical:12),decoration:BoxDecoration(color:const Color(0xFF5A3921),borderRadius:BorderRadius.circular(30),border:Border.all(color:const Color(0xFFD9A36A),width:2),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.35),blurRadius:18)]),child:const Text('MY LIFE',style:TextStyle(fontFamily:'serif',fontSize:20,fontWeight:FontWeight.bold,color:Color(0xFFFFE2B2),letterSpacing:2)))),
          ..._branchLabels(groups),
          ..._leafWidgets(filtered),
        ])));
      })),
      Padding(padding:const EdgeInsets.fromLTRB(14,8,14,14),child:Row(children:[
        _smallAction(Icons.center_focus_strong,'Fit',(){search.clear();setState((){});}),
        const SizedBox(width:8),Expanded(child:FilledButton.icon(onPressed:addPerson,icon:const Icon(Icons.person_add_alt_1),label:const Text('Add Person'),style:FilledButton.styleFrom(backgroundColor:const Color(0xFFD6A65D),foregroundColor:const Color(0xFF1B160F),padding:const EdgeInsets.symmetric(vertical:15)))),
        const SizedBox(width:8),_smallAction(Icons.account_tree_outlined,'Branch',addPerson),
      ]))
    ])));
  }
  Widget _stat(IconData icon,String value,String label)=>Expanded(child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white10)),child:Row(children:[Icon(icon,color:mint,size:22),const SizedBox(width:9),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold)),Text(label,style:const TextStyle(fontSize:11,color:Color(0xFFA4B7AB)))]) ])));
  Widget _smallAction(IconData icon,String label,VoidCallback fn)=>OutlinedButton(onPressed:fn,style:OutlinedButton.styleFrom(foregroundColor:cream,side:const BorderSide(color:Color(0xFF466458)),padding:const EdgeInsets.symmetric(horizontal:12,vertical:14)),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:19),Text(label,style:const TextStyle(fontSize:10))]));
  List<Widget> _branchLabels(List<String> groups){final positions={'Family':const Offset(115,300),'School':const Offset(345,315),'Coaching':const Offset(440,500),'College':const Offset(170,575),'Friends':const Offset(370,645)};return groups.map((g){final p=positions[g]!;return Positioned(left:p.dx,top:p.dy,child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:9),decoration:BoxDecoration(color:groupColor(g).withOpacity(.18),borderRadius:BorderRadius.circular(22),border:Border.all(color:groupColor(g),width:1.4)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(_groupIcon(g),size:15,color:groupColor(g)),const SizedBox(width:6),Text(g.toUpperCase(),style:TextStyle(fontSize:11,fontWeight:FontWeight.bold,color:groupColor(g),letterSpacing:.7))])));}).toList();}
  IconData _groupIcon(String g)=>switch(g){'Family'=>Icons.diversity_3,'School'=>Icons.menu_book,'Coaching'=>Icons.auto_graph,'College'=>Icons.school,_=>Icons.people};
  List<Widget> _leafWidgets(List<Person> list){
    final pos=[const Offset(65,180),const Offset(105,225),const Offset(460,205),const Offset(520,250),const Offset(20,320),const Offset(35,365),const Offset(75,410),const Offset(505,410),const Offset(555,455),const Offset(70,550),const Offset(100,610),const Offset(470,610),const Offset(530,665),const Offset(230,140),const Offset(390,140),const Offset(190,450)];
    return List.generate(list.length,(i){final p=list[i],o=pos[i%pos.length],c=groupColor(p.group);return Positioned(left:o.dx,top:o.dy,child:GestureDetector(onTap:()=>openPerson(p),child:Column(mainAxisSize:MainAxisSize.min,children:[
      Transform.rotate(angle:(i.isEven?-.35:.35),child:Container(width:25,height:15,decoration:BoxDecoration(color:const Color(0xFFB8E7A2),borderRadius:const BorderRadius.only(topLeft:Radius.circular(15),topRight:Radius.circular(2),bottomLeft:Radius.circular(2)),border:Border.all(color:const Color(0xFFD9F5C7),width:.7),boxShadow:[BoxShadow(color:mint.withOpacity(.2),blurRadius:8)]))),
      const SizedBox(height:2),Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),decoration:BoxDecoration(color:const Color(0xFF14261F).withOpacity(.96),borderRadius:BorderRadius.circular(12),border:Border.all(color:c.withOpacity(.75))),child:Text(p.name,style:const TextStyle(color:Color(0xFFE4F0DF),fontSize:11,fontWeight:FontWeight.w600)))
    ])));});
  }
}

class TreePainter extends CustomPainter {
 @override void paint(Canvas canvas,Size size){
  final wood=Paint()..color=const Color(0xFF80502F)..style=PaintingStyle.stroke..strokeCap=StrokeCap.round;
  final path=Path()..moveTo(320,720)..cubicTo(285,610,335,510,300,405)..cubicTo(275,310,315,220,320,125);
  wood.strokeWidth=48;canvas.drawPath(path,wood);
  final highlight=Paint()..color=const Color(0xFFB77A48)..style=PaintingStyle.stroke..strokeCap=StrokeCap.round..strokeWidth=5;
  canvas.drawPath(Path()..moveTo(309,710)..cubicTo(285,600,320,515,288,405)..cubicTo(272,315,305,220,310,130),highlight);
  final branches=[
   [Offset(305,430),Offset(240,370),Offset(185,320),Offset(130,305)],
   [Offset(305,410),Offset(375,365),Offset(430,330),Offset(500,320)],
   [Offset(310,520),Offset(390,490),Offset(445,470),Offset(505,455)],
   [Offset(305,560),Offset(245,565),Offset(205,590),Offset(160,610)],
   [Offset(315,600),Offset(365,635),Offset(420,660),Offset(470,675)],
   [Offset(315,300),Offset(270,240),Offset(225,205),Offset(170,190)],
   [Offset(330,280),Offset(390,225),Offset(435,190),Offset(490,175)],
  ];
  for(var i=0;i<branches.length;i++){final b=branches[i],p=Path()..moveTo(b[0].dx,b[0].dy)..cubicTo(b[1].dx,b[1].dy,b[2].dx,b[2].dy,b[3].dx,b[3].dy);wood.strokeWidth=i<2?19:13;canvas.drawPath(p,wood);canvas.drawPath(p,highlight..strokeWidth=2);}
  final roots=Paint()..color=const Color(0xFF79502F)..style=PaintingStyle.stroke..strokeWidth=13..strokeCap=StrokeCap.round;
  for(final end in [Offset(120,770),Offset(210,790),Offset(420,785),Offset(530,755)]){canvas.drawPath(Path()..moveTo(320,720)..quadraticBezierTo((320+end.dx)/2,750,end.dx,end.dy),roots);}
 }
 @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class PersonSheet extends StatefulWidget {
 const PersonSheet({super.key,required this.person,required this.onChanged});
 final Person person;final VoidCallback onChanged;
 @override State<PersonSheet> createState()=>_PersonSheetState();
}
class _PersonSheetState extends State<PersonSheet>{
 int tab=0;
 Future<void> addMemory()async{
  final title=TextEditingController(),note=TextEditingController(),date=TextEditingController(text:DateTime.now().toString().substring(0,10));
  final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(backgroundColor:panel,title:const Text('Add a memory'),content:Column(mainAxisSize:MainAxisSize.min,children:[_input(title,'Memory title'),_input(date,'Date'),_input(note,'What happened?',lines:3)]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save'))]));
  if(ok==true&&title.text.trim().isNotEmpty){setState(()=>widget.person.memories.insert(0,Memory(title.text.trim(),date.text.trim(),note.text.trim())));widget.onChanged();}
 }
 static Widget _input(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:9),child:TextField(controller:c,maxLines:lines,decoration:InputDecoration(labelText:label)));
 @override Widget build(BuildContext context){
  final p=widget.person;
  return Container(height:MediaQuery.of(context).size.height*.78,decoration:const BoxDecoration(color:Color(0xFF10231D),borderRadius:BorderRadius.vertical(top:Radius.circular(28))),child:Column(children:[
   const SizedBox(height:12),Container(width:42,height:4,decoration:BoxDecoration(color:Colors.white30,borderRadius:BorderRadius.circular(8))),
   Padding(padding:const EdgeInsets.fromLTRB(22,22,22,15),child:Row(children:[CircleAvatar(radius:34,backgroundColor:const Color(0xFF345D49),child:Text(p.name.isEmpty?'?':p.name[0].toUpperCase(),style:const TextStyle(fontSize:26,color:mint))),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p.name,style:const TextStyle(fontFamily:'serif',fontSize:27,fontWeight:FontWeight.bold)),Text(p.role,style:const TextStyle(color:mint)),Text('${p.place}  ·  ${p.year}',style:const TextStyle(color:Colors.white60,fontSize:12))])),IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close))])),
   Row(
    children: List.generate(3, (i) {
     const labels = ['Memories', 'Details', 'Photos'];
     return Expanded(
      child: TextButton(
       onPressed: () => setState(() => tab = i),
       child: Text(labels[i], style: TextStyle(
        color: tab == i ? mint : Colors.white54,
        fontWeight: tab == i ? FontWeight.bold : FontWeight.normal,
       )),
      ),
     );
    }),
   ),
   const Divider(color:Colors.white12,height:1),
   Expanded(child:tab==0?ListView(padding:const EdgeInsets.all(20),children:[
    if(p.memories.isEmpty)const Padding(padding:EdgeInsets.all(25),child:Text('No memories yet. Add the first moment you remember.',textAlign:TextAlign.center,style:TextStyle(color:Colors.white54))),
    ...p.memories.map((m)=>Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF172F26),borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white10)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:9,height:9,margin:const EdgeInsets.only(top:5),decoration:const BoxDecoration(color:mint,shape:BoxShape.circle)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(m.date,style:const TextStyle(color:mint,fontSize:11)),Text(m.title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15)),if(m.note.isNotEmpty)Text(m.note,style:const TextStyle(color:Colors.white70,height:1.4))]))]))),
    FilledButton.icon(onPressed:addMemory,icon:const Icon(Icons.add),label:const Text('Add Memory'))
   ]):tab==1?Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_detail('Relationship',p.role),_detail('Branch',p.group),_detail('Place',p.place),_detail('Year met',p.year),_detail('Memories stored',p.memories.length.toString())])):const Center(child:Text('Photo memories can be added in a future update.',style:TextStyle(color:Colors.white54)))),
  ]));
 }
 Widget _detail(String k,String v)=>Padding(padding:const EdgeInsets.only(bottom:18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(k,style:const TextStyle(color:mint,fontSize:11)),Text(v.isEmpty?'Not added':v,style:const TextStyle(fontSize:16))]));
}
