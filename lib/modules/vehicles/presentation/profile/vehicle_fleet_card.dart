import 'package:flutter/material.dart';
import '../vehicle_view_data.dart';
import '../../../local_finance/presentation/cash_journal_card.dart';
import '../../../../core/widgets/compact_list_controls.dart';

// Identity row retained from original VehicleFleetCard; operational rows removed.
class VehicleFleetCard extends StatelessWidget {
 const VehicleFleetCard({super.key,required this.vehicle,required this.onView,required this.onEdit,required this.onDelete,this.onExpense});
 final VehicleViewData vehicle;
 final VoidCallback onView,onEdit,onDelete;
 final VoidCallback? onExpense;
 @override Widget build(BuildContext context) {
 final v=vehicle, tt=Theme.of(context).textTheme, colors=Theme.of(context).colorScheme;
 final kind=[v.type,if(v.wheels.isNotEmpty) '${v.wheels} ${listText(context,"تایر","ټایر")}'].join(' · ');
 final title=[kind,[v.make,v.model].where((s)=>s.isNotEmpty).join(' ')].where((s)=>s.isNotEmpty).join(' · ');
 return FinanceSurface(onTap:onView,child:Row(children:[
 Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
 Text(title,style:tt.titleSmall,maxLines:1,overflow:TextOverflow.ellipsis),
 Row(children:[if(v.plate.isNotEmpty)...[Flexible(child:Text('${listText(context,"نمبر پلیت","پلېټ نمبر")}: ${v.plate}',maxLines:1,overflow:TextOverflow.ellipsis,style:tt.bodySmall?.copyWith(color:colors.onSurfaceVariant))),const Text(' · ')],
 Flexible(child:Text('${listText(context,"موتر شماره","موټر شمېره")} ${v.number}',maxLines:1,overflow:TextOverflow.ellipsis,style:tt.bodySmall?.copyWith(color:colors.onSurfaceVariant)))]) ])),
 PopupMenuButton<String>(onSelected:(s){switch(s){case 'view':onView();break;case 'edit':onEdit();break;case 'delete':onDelete();break;case 'expense':onExpense?.call();break;}},itemBuilder:(_)=>[
 PopupMenuItem(value:'view',child:Text(listText(context,'پرونده موتر','د موټر دوسیه'))),
 if(onExpense!=null) PopupMenuItem(value:'expense',child:Text(listText(context,'ثبت مصرف','لګښت ثبت کړئ'))),
 PopupMenuItem(value:'edit',child:Text(listText(context,'ویرایش','سمون'))),
 PopupMenuItem(value:'delete',child:Text(listText(context,'حذف','لرې کول')))])]));
 }
}
