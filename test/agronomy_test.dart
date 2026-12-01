import 'package:flutter_test/flutter_test.dart';
import 'package:ardhilab/agronomy/soil_engine.dart';
void main() {
 test('rejects particle fractions that do not total 100', () {
  expect(() => SoilEngine.analyze(sand:50,silt:30,clay:10,ph:6),throwsArgumentError);
 });
 test('classifies loam and screens acidity', () {
  final r=SoilEngine.analyze(sand:40,silt:40,clay:20,ph:5.2);
  expect(r.texture,'Loam');
  expect(r.status,contains('Acidic'));
 });
 test('nutrient estimates scale by area', () {
  final p=SoilEngine.nutrients(crop:'Maize',yieldTPerHa:4,areaHa:2,nCredit:0,pCredit:0,kCredit:0);
  expect(p.n,176);
 });
}