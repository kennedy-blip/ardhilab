import 'package:flutter/material.dart';
enum ArdhiTheme { loamObsidian,daylightShamba,fieldContrast }
class AppTheme {
 static ThemeData build(ArdhiTheme mode) {
  final dark=mode!=ArdhiTheme.daylightShamba;
  final bg=mode==ArdhiTheme.fieldContrast?const Color(0xff080808):dark?const Color(0xff101b1b):const Color(0xffedf4ed);
  final surface=mode==ArdhiTheme.fieldContrast?const Color(0xff171717):dark?const Color(0xff1b2b29):Colors.white.withValues(alpha:.9);
  final accent=mode==ArdhiTheme.fieldContrast?const Color(0xffffd54f):const Color(0xff4ed49a);
  return ThemeData(useMaterial3:true,brightness:dark?Brightness.dark:Brightness.light,scaffoldBackgroundColor:bg,
   colorScheme:ColorScheme.fromSeed(seedColor:accent,brightness:dark?Brightness.dark:Brightness.light),
   cardTheme:CardThemeData(color:surface.withValues(alpha:.85),elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22),side:BorderSide(color:accent.withValues(alpha:.22)))),
   inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:surface,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none)));
 }
}