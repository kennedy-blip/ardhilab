class Plot {
 final String id,name,crop,notes,createdAt;
 final double areaHa,ph,sand,silt,clay;
 const Plot({required this.id,required this.name,required this.crop,required this.notes,required this.createdAt,required this.areaHa,required this.ph,required this.sand,required this.silt,required this.clay});
 Map<String,dynamic> toJson()=>{'id':id,'name':name,'crop':crop,'notes':notes,'createdAt':createdAt,'areaHa':areaHa,'ph':ph,'sand':sand,'silt':silt,'clay':clay};
 factory Plot.fromJson(Map<String,dynamic> j)=>Plot(id:j['id'],name:j['name'],crop:j['crop'],notes:j['notes']??'',createdAt:j['createdAt'],areaHa:(j['areaHa'] as num).toDouble(),ph:(j['ph'] as num).toDouble(),sand:(j['sand'] as num).toDouble(),silt:(j['silt'] as num).toDouble(),clay:(j['clay'] as num).toDouble());
}