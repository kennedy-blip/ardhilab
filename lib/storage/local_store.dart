import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plot.dart';
class LocalStore {
 static const _key='ardhilab.plots.v1';
 Future<List<Plot>> loadPlots() async {
  final p=await SharedPreferences.getInstance();final raw=p.getString(_key);if(raw==null)return [];
  try{return (jsonDecode(raw) as List).map((e)=>Plot.fromJson(Map<String,dynamic>.from(e))).toList();}catch(_){return [];}
 }
 Future<void> savePlots(List<Plot> plots) async {final p=await SharedPreferences.getInstance();await p.setString(_key,jsonEncode(plots.map((e)=>e.toJson()).toList()));}
 Future<bool> get isAvailable async=>(await SharedPreferences.getInstance()).getKeys().isNotEmpty;
}