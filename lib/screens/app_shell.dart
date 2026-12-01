import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../agronomy/soil_engine.dart';
import '../models/plot.dart';
import '../storage/local_store.dart';
import '../theme/app_theme.dart';

class AppShell extends StatefulWidget {
 final ArdhiTheme theme; final ValueChanged<ArdhiTheme> onThemeChanged;
 const AppShell({super.key,required this.theme,required this.onThemeChanged});
 @override State<AppShell> createState()=>_AppShellState();
}
class _AppShellState extends State<AppShell> {
 final store=LocalStore(); final plots=<Plot>[];
 int tab=0; bool admin=true,loading=true; String crop='Maize',filter='';
 final sand=TextEditingController(text:'40'),silt=TextEditingController(text:'40'),clay=TextEditingController(text:'20'),ph=TextEditingController(text:'5.8');
 final area=TextEditingController(text:'1'),yieldTarget=TextEditingController(text:'4'),name=TextEditingController(),notes=TextEditingController();
 SoilResult? result; NutrientPlan? plan;
 final crops=['Maize','Beans','Potatoes','Kale / Sukuma Wiki','Tea / Coffee'];
 @override void initState(){super.initState();_load();}
 Future<void> _load() async {plots.addAll(await store.loadPlots());if(mounted)setState(()=>loading=false);}
 double _n(TextEditingController c)=>double.parse(c.text.trim());
 Future<void> _save() async=>store.savePlots(plots);
 void _calculate(){
  try{
   final r=SoilEngine.analyze(sand:_n(sand),silt:_n(silt),clay:_n(clay),ph:_n(ph));
   final p=SoilEngine.nutrients(crop:crop,yieldTPerHa:_n(yieldTarget),areaHa:_n(area),nCredit:0,pCredit:0,kCredit:0);
   setState((){result=r;plan=p;});
  }catch(e){_message(e.toString());}
 }
 void _message(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));
 Future<void> _addPlot() async {
  try{
   final r=SoilEngine.analyze(sand:_n(sand),silt:_n(silt),clay:_n(clay),ph:_n(ph));
   if(name.text.trim().isEmpty)throw ArgumentError('Enter a plot name.');
   plots.insert(0,Plot(id:DateTime.now().microsecondsSinceEpoch.toString(),name:name.text.trim(),crop:crop,notes:notes.text.trim(),
    createdAt:DateTime.now().toIso8601String(),areaHa:_n(area),ph:r.ph,sand:_n(sand),silt:_n(silt),clay:_n(clay)));
   await _save();name.clear();notes.clear();setState(()=>tab=1);_message('Plot saved offline.');
  }catch(e){_message(e.toString());}
 }
 @override Widget build(BuildContext context){
  final wide=MediaQuery.sizeOf(context).width>=850;
  final pages=[_soilPage(),_plotsPage(),_planPage(),_settingsPage()];
  return Scaffold(
   appBar:AppBar(title:const Row(children:[Icon(Icons.grass,color:Color(0xff4ed49a)),SizedBox(width:9),Text('ArdhiLab',style:TextStyle(fontWeight:FontWeight.w800)),SizedBox(width:10),Text('FIELD INTELLIGENCE',style:TextStyle(fontSize:9,letterSpacing:1.5))]),
    actions:[if(!wide)PopupMenuButton<bool>(initialValue:admin,onSelected:(v)=>setState(()=>admin=v),itemBuilder:(_)=>const [PopupMenuItem(value:true,child:Text('Lead Agronomist')),PopupMenuItem(value:false,child:Text('Field Staff'))])]),
   body:SafeArea(child:Row(children:[if(wide)_rail(),Expanded(child:loading?const Center(child:CircularProgressIndicator()):AnimatedSwitcher(duration:const Duration(milliseconds:250),child:pages[tab]))])),
   bottomNavigationBar:wide?null:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [
    NavigationDestination(icon:Icon(Icons.science_outlined),label:'Soil Calc'),NavigationDestination(icon:Icon(Icons.map_outlined),label:'Plot Logs'),
    NavigationDestination(icon:Icon(Icons.inventory_2_outlined),label:'Input Plan'),NavigationDestination(icon:Icon(Icons.tune),label:'Settings')]));
 }
 Widget _rail()=>NavigationRail(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),labelType:NavigationRailLabelType.all,
  destinations:const [NavigationRailDestination(icon:Icon(Icons.science),label:Text('Soil Calc')),NavigationRailDestination(icon:Icon(Icons.map),label:Text('Plot Logs')),
   NavigationRailDestination(icon:Icon(Icons.inventory),label:Text('Input Plan')),NavigationRailDestination(icon:Icon(Icons.settings),label:Text('Settings'))]);
 Widget _page(String title,String sub,List<Widget> children)=>SingleChildScrollView(padding:const EdgeInsets.all(22),
  child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1050),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(title,style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:5),Text(sub),
   const SizedBox(height:22),...children])));
 Widget _card(String title,List<Widget> children)=>Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Text(title,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:16)),const SizedBox(height:14),...children])));
 Widget _field(String label,TextEditingController c,{String? suffix})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,
  keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label,suffixText:suffix)));
 Widget _soilPage()=>_page('Soil diagnostics','Texture classification • acidity screening • crop nutrient planning',[
  _card('SOIL SAMPLE · TEXTURE & pH',[Wrap(spacing:10,runSpacing:4,children:[SizedBox(width:145,child:_field('Sand',sand,suffix:'%')),
   SizedBox(width:145,child:_field('Silt',silt,suffix:'%')),SizedBox(width:145,child:_field('Clay',clay,suffix:'%')),SizedBox(width:145,child:_field('Soil pH',ph))]),
   const Text('Particle fractions should total 100% (±1%). Use a representative sample.',style:TextStyle(fontSize:12))]),
  _card('CROP & PLOT TARGET',[DropdownButtonFormField<String>(value:crop,decoration:const InputDecoration(labelText:'Crop'),
   items:crops.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(),onChanged:(v)=>setState(()=>crop=v!)),
   const SizedBox(height:12),Wrap(spacing:12,children:[SizedBox(width:160,child:_field('Plot area',area,suffix:'ha')),
    SizedBox(width:160,child:_field('Target yield',yieldTarget,suffix:'t/ha'))]),
   FilledButton.icon(onPressed:_calculate,icon:const Icon(Icons.calculate),label:const Text('Run diagnostics'))]),
  if(result!=null)_card('DIAGNOSTIC RESULT',[_metric('Texture class',result!.texture),_metric('Soil pH',result!.ph.toStringAsFixed(1)),
   _metric('Soil status',result!.status),_metric('Lime screening',result!.limeScreenTonnesPerHa==0?'No low-pH flag':'Further lime test required'),
   Text(result!.caveat,style:const TextStyle(fontSize:12))]),
  _card('SAVE FIELD OBSERVATION',[TextField(controller:name,decoration:const InputDecoration(labelText:'Plot / block name')),
   const SizedBox(height:10),TextField(controller:notes,maxLines:2,decoration:const InputDecoration(labelText:'Field notes / manure / growth observations')),
   const SizedBox(height:12),OutlinedButton.icon(onPressed:_addPlot,icon:const Icon(Icons.save),label:const Text('Save plot offline'))])
 ]);
 Widget _metric(String a,String b)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
  Text(a),Flexible(child:Text(b,style:const TextStyle(fontWeight:FontWeight.bold),textAlign:TextAlign.end))]));
 Widget _plotsPage()=>_page('Plot registry','Local field records stored on this device',[
  TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Search plots'),onChanged:(v)=>setState(()=>filter=v)),
  const SizedBox(height:14),if(plots.isEmpty)const Center(child:Padding(padding:EdgeInsets.all(35),child:Text('No plots recorded yet. Add your first plot from Soil Calc.'))),
  ...plots.where((p)=>p.name.toLowerCase().contains(filter.toLowerCase())||p.crop.toLowerCase().contains(filter.toLowerCase())).map((p)=>Card(child:ListTile(
   leading:const CircleAvatar(child:Icon(Icons.grass)),title:Text(p.name),subtitle:Text(p.crop+' • '+p.areaHa.toString()+' ha • pH '+p.ph.toString()),
   trailing:admin?IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{setState(()=>plots.removeWhere((x)=>x.id==p.id));await _save();}):const Icon(Icons.chevron_right),
   onTap:()=>showDialog(context:context,builder:(c)=>AlertDialog(title:Text(p.name),content:Text('Sand: '+p.sand.toString()+'%, silt: '+p.silt.toString()+'%, clay: '+p.clay.toString()+'%\nNotes: '+p.notes+'\nSaved: '+p.createdAt),
    actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Close'))]))))),
 ]);
 Widget _planPage()=>_page('Seasonal input plan','Nutrient targets shown as nutrient quantities, not fertilizer bag weights',[
  _card('CURRENT CALCULATION',[if(plan==null)const Text('Run a calculation in Soil Calc to generate the nutrient plan.') else ...[
   _metric('Nitrogen (N)',plan!.n.toStringAsFixed(1)+' kg'),_metric('Phosphate (P₂O₅)',plan!.p2o5.toStringAsFixed(1)+' kg'),
   _metric('Potash (K₂O)',plan!.k2o.toStringAsFixed(1)+' kg'),const Divider(),
   const Text('These totals are planning estimates, not product bag weights. Product grade, soil-test credits, placement and locally validated crop recommendations are required before conversion to fertilizer quantities.',style:TextStyle(fontSize:12))]]),
  _card('INPUT COST ASSUMPTIONS',[const Text('No market prices are invented. Enter current supplier quotes and fertilizer grades with a qualified agronomist before issuing a costed plan.')])
 ]);
 Widget _settingsPage()=>_page('Settings & APK centre','Workspace preferences and access controls',[
  _card('APPEARANCE',[DropdownButtonFormField<ArdhiTheme>(value:widget.theme,decoration:const InputDecoration(labelText:'Theme mode'),
   items:const [DropdownMenuItem(value:ArdhiTheme.loamObsidian,child:Text('Loam Obsidian')),DropdownMenuItem(value:ArdhiTheme.daylightShamba,child:Text('Daylight Shamba')),
    DropdownMenuItem(value:ArdhiTheme.fieldContrast,child:Text('High-Contrast Field'))],onChanged:(v){if(v!=null)widget.onThemeChanged(v);})]),
  _card('USER ROLE',[SwitchListTile(value:admin,onChanged:(v)=>setState(()=>admin=v),title:Text(admin?'Lead Agronomist / Farm Manager':'Field Scout / Farmer'),
   subtitle:Text(admin?'Administrative controls enabled.':'Deletion and configuration controls locked.'),secondary:const Icon(Icons.verified_user))]),
  _card('LOCAL DATA',[FutureBuilder<bool>(future:store.isAvailable,builder:(c,s)=>_metric('Local preference storage',s.data==true?'Available':'Ready on first save')),
   _metric('Saved plots',plots.length.toString()),const Text('Data is stored on this device. Clearing browser or app data can remove records; maintain independent backups.',style:TextStyle(fontSize:12))]),
  _card('ANDROID APK',[const Text('Download the latest signed release APK from the project GitHub releases. A tagged release is required.'),const SizedBox(height:10),
   FilledButton.icon(onPressed:()async{final uri=Uri.parse('https://github.com/kennedy-blip/ardhilab/releases/latest/download/app-release.apk');
    if(!await launchUrl(uri,mode:LaunchMode.externalApplication))_message('Could not open the APK download link.');},
    icon:const Icon(Icons.android),label:const Text('Download Android APK'))])
 ]);
 @override void dispose(){for(final c in [sand,silt,clay,ph,area,yieldTarget,name,notes]){c.dispose();}super.dispose();}
}
