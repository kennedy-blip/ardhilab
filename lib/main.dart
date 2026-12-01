import 'package:flutter/material.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';
void main(){WidgetsFlutterBinding.ensureInitialized();runApp(const ArdhiLabApp());}
class ArdhiLabApp extends StatefulWidget {const ArdhiLabApp({super.key});@override State<ArdhiLabApp> createState()=>_ArdhiLabAppState();}
class _ArdhiLabAppState extends State<ArdhiLabApp>{
 ArdhiTheme theme=ArdhiTheme.loamObsidian;
 @override Widget build(BuildContext context)=>MaterialApp(title:'ArdhiLab',debugShowCheckedModeBanner:false,theme:AppTheme.build(theme),home:AppShell(theme:theme,onThemeChanged:(v)=>setState(()=>theme=v)));
}