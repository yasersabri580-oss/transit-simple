import 'package:flutter/material.dart';
import '../../../../core/widgets/compact_list_controls.dart';
import '../vehicle_view_data.dart';
import '../profile/vehicle_fleet_card.dart';
class VehiclesPage extends StatelessWidget {
 const VehiclesPage({super.key,required this.rows,required this.total,required this.page,required this.pageSize,required this.search,required this.onSearch,required this.onFilter,required this.onPage,required this.onPageSize,required this.onAdd,required this.onView,required this.onEdit,required this.onDelete,this.onExpense,this.activeFilters=0,this.loading=false});
 final List<VehicleViewData> rows;
 final int total,page,pageSize,activeFilters;
 final String search;
 final ValueChanged<String> onSearch;
 final ValueChanged<int> onPage,onPageSize;
 final VoidCallback onFilter,onAdd;
 final ValueChanged<VehicleViewData> onView,onEdit,onDelete;
 final ValueChanged<VehicleViewData>? onExpense;
 final bool loading;
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Padding(padding:const EdgeInsets.all(8),child:CompactCardTable<VehicleViewData>(
 rows:rows,loading:loading,emptyLabel:listText(context,'موتری پیدا نشد','موټر ونه موندل شو'),
 header:Column(children:[Row(children:[Expanded(child:Text(listText(context,'وسایط','وسایط'),style:Theme.of(context).textTheme.titleLarge)),FilledButton.icon(onPressed:onAdd,icon:const Icon(Icons.add),label:Text(listText(context,'افزودن','زیاتول')))]),AppSearchField(value:search,onChanged:onSearch,onFilterPressed:onFilter,activeFilters:activeFilters)]),
 footer:CompactPageFooter(page:page,pageSize:pageSize,total:total,onPage:onPage,onPageSize:onPageSize),
 itemBuilder:(_,v)=>VehicleFleetCard(key:ValueKey(v.id),vehicle:v,onView:()=>onView(v),onEdit:()=>onEdit(v),onDelete:()=>onDelete(v),onExpense:onExpense==null?null:()=>onExpense!(v)))));
}
