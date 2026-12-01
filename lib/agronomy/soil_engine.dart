import 'dart:math' as math;

class SoilResult {
  final String texture, status, caveat;
  final double ph, limeScreenTonnesPerHa;
  const SoilResult(this.texture,this.ph,this.status,this.limeScreenTonnesPerHa,this.caveat);
}
class NutrientPlan {
  final double n,p2o5,k2o,areaHa;
  const NutrientPlan({required this.n,required this.p2o5,required this.k2o,required this.areaHa});
}
class SoilEngine {
  static SoilResult analyze({required double sand,required double silt,required double clay,required double ph}) {
    if ([sand,silt,clay].any((v)=>v<0||v>100)||(sand+silt+clay-100).abs()>1) throw ArgumentError('Sand, silt and clay must total 100% (±1%).');
    if (ph<0||ph>14) throw ArgumentError('Soil pH must be between 0 and 14.');
    final texture=_texture(sand,silt,clay);
    final status=ph<5.5?'Acidic - needs laboratory assessment':ph>7.5?'Alkaline - review':'pH in common target range';
    final screen=ph<5?2.0:ph<5.5?1.0:0.0;
    return SoilResult(texture,ph,status,screen,'Screening flag only. pH alone cannot calculate lime requirement. Obtain buffer pH / exchangeable acidity, target pH, soil depth and lime effective CCE before setting a rate.');
  }
  static String _texture(double sand,double silt,double clay) {
    if(clay>=40&&sand<=45&&silt<40)return 'Clay';
    if(clay>=40&&silt>=40)return 'Silty Clay';
    if(clay>=35&&sand>45)return 'Sandy Clay';
    if(clay>=27&&clay<40&&sand>20&&sand<=45)return 'Clay Loam';
    if(clay>=27&&silt>=40&&sand<=20)return 'Silty Clay Loam';
    if(clay>=20&&sand>45)return 'Sandy Clay Loam';
    if(silt>=80&&clay<12)return 'Silt';
    if(silt>=50&&clay<27&&sand<=50)return 'Silt Loam';
    if(clay>=7&&clay<27&&sand>=23&&sand<=52&&silt>=28&&silt<50)return 'Loam';
    if(sand>=70&&clay<15&&silt<30)return 'Sandy';
    if(sand>=43&&sand<85&&clay<20&&silt<50)return 'Sandy Loam';
    return 'Transitional — verify soil texture triangle';
  }
  static NutrientPlan nutrients({required String crop,required double yieldTPerHa,required double areaHa,required double nCredit,required double pCredit,required double kCredit}) {
    if(yieldTPerHa<=0||areaHa<=0)throw ArgumentError('Yield target and plot area must be positive.');
    const c=<String,List<double>>{'Maize':[22,9,18],'Beans':[35,7,20],'Potatoes':[5,1.2,7],'Kale / Sukuma Wiki':[4.5,.8,4.5],'Tea / Coffee':[18,3,8]};
    final v=c[crop]??c['Maize']!;
    double net(double coeff,double credit)=>math.max(0.0,coeff*yieldTPerHa-math.max(0.0,credit)).toDouble();
    return NutrientPlan(n:net(v[0],nCredit)*areaHa,p2o5:net(v[1],pCredit)*areaHa,k2o:net(v[2],kCredit)*areaHa,areaHa:areaHa);
  }
}