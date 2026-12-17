import 'package:flutter/material.dart';
import '../../../../core/widgets/compact_list_controls.dart';
import '../../../local_finance/presentation/cash_journal_card.dart';
import '../vehicle_view_data.dart';
class VehicleProfileWorkspace extends StatelessWidget {
 const VehicleProfileWorkspace({super.key,required this.vehicle,required this.cashBalance,required this.onEditCash,required this.onEdit,required this.onExpense,required this.adjusted,required this.direct,required this.trip,required this.cargo,required this.expenseSummary,required this.expenses,required this.search,required this.onSearch,required this.onFilter,required this.onOpenExpense,required this.documents,required this.reports,required this.page,required this.pageSize,required this.total,required this.onPage,required this.onPageSize});
 final VehicleViewData vehicle;
 final String cashBalance,adjusted,direct,trip,cargo,expenseSummary,search;
 final VoidCallback onEditCash,onEdit,onExpense,onFilter;
 final ValueChanged<String> onSearch;
 final ValueChanged<VehicleExpenseRow> onOpenExpense;
 final List<VehicleExpenseRow> expenses;
 final Widget documents,reports;
 final int page,pageSize,total;
 final ValueChanged<int> onPage,onPageSize;
 @override Widget build(BuildContext context){
 String t(String a,String b)=>listText(context,a,b);
 Widget line(String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Row(children:[Expanded(child:Text(label)),Flexible(child:Text(value,textAlign:TextAlign.end))]));
 Widget section(String title,List<Widget> children)=>FinanceSurface(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(title,style:Theme.of(context).textTheme.titleSmall),const Divider(),...children]));
 return Directionality(textDirection:TextDirection.rtl,child:DefaultTabController(length:4,child:Scaffold(
 appBar:AppBar(title:Text('${t("موتر شماره","موټر شمېره")} ${vehicle.number}'),actions:[IconButton(onPressed:onEdit,icon:const Icon(Icons.edit_outlined))]),
 body:Column(children:[
 Padding(padding:const EdgeInsets.all(8),child:Column(children:[
 FinanceSurface(child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t('صندوق موتر','د موټر صندوق')),Text(cashBalance,style:Theme.of(context).textTheme.titleLarge)])),IconButton(onPressed:onEditCash,icon:const Icon(Icons.edit_outlined))])),
 const SizedBox(height:4),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:onExpense,icon:const Icon(Icons.add),label:Text(t('ثبت مصرف','لګښت ثبت کړئ'))))])),
 TabBar(isScrollable:true,tabs:[Tab(text:t('خلاصه','لنډیز')),Tab(text:t('گردش‌ها','راکړې ورکړې')),Tab(text:t('اسناد','اسناد')),Tab(text:t('گزارش‌ها','راپورونه'))]),
 Expanded(child:TabBarView(children:[
 ListView(padding:const EdgeInsets.all(8),children:[section(t('خلاصه مصارف','د لګښتونو لنډیز'),[line(t('مصارف تعدیل شده','تعدیل شوي لګښتونه'),adjusted),line(t('مصارف مستقیم موتر','د موټر مستقیم لګښتونه'),direct),line(t('مصارف سفرها','د سفرونو لګښتونه'),trip),line(t('مصارف بارها','د بارونو لګښتونه'),cargo)]),const SizedBox(height:8),section(t('مشخصات موتر','د موټر معلومات'),[line(t('نوع','ډول'),vehicle.type),line(t('نمبر پلیت','پلېټ نمبر'),vehicle.plate),line(t('تعداد تایر','د ټایرونو شمېر'),vehicle.wheels),for(final e in vehicle.details.entries)line(e.key,e.value)])]),
 Padding(padding:const EdgeInsets.all(8),child:CompactCardTable<VehicleExpenseRow>(rows:expenses,emptyLabel:t('مصرفی ثبت نشده','لګښت نه دی ثبت شوی'),header:Column(children:[AppSearchField(value:search,onChanged:onSearch,onFilterPressed:onFilter),const SizedBox(height:4),section(t('خلاصه مصارف','د لګښتونو لنډیز'),[Text(expenseSummary)])]),footer:CompactPageFooter(page:page,pageSize:pageSize,total:total,onPage:onPage,onPageSize:onPageSize),itemBuilder:(_,r)=>CashJournalCard(key:ValueKey(r.id),kind:FinanceVisualKind.expense,title:r.title,amount:r.amount,date:r.date,description:r.description,onTap:()=>onOpenExpense(r)))),
 documents,reports]))]))));
 }
}
