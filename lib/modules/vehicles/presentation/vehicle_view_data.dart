class VehicleViewData {
 const VehicleViewData({required this.id,required this.number,required this.type, this.wheels='',this.plate='',this.make='',this.model='',this.details=const {}});
 final Object id;
 final String number,type,wheels,plate,make,model;
 final Map<String,String> details;
}
class VehicleExpenseRow {
 const VehicleExpenseRow({required this.id,required this.title,required this.amount,required this.date,this.description});
 final Object id;
 final String title,amount,date;
 final String? description;
}
