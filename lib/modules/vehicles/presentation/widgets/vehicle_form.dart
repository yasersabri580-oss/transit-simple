import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/compact_list_controls.dart';
// Original field order and progressive technical section; host owns validation/save.
class VehicleForm extends StatefulWidget {
 const VehicleForm({super.key,required this.initial,required this.types,required this.ownershipTypes,required this.owners,required this.onSave,this.saving=false});
 final Map<String,String> initial,types,ownershipTypes,owners;
 final ValueChanged<Map<String,String>> onSave;
 final bool saving;
 @override State<VehicleForm> createState()=>_VehicleFormState();
}
class _VehicleFormState extends State<VehicleForm>{
 late final Map<String,TextEditingController> fields={for(final k in ['number','wheels','plate','capacity','make','model','year','chassis','engine','registeredAt','notes']) k:TextEditingController(text:widget.initial[k]??'')};
 late final Map<String,String> selections={for(final k in ['type','ownership','owner','unit','status']) k:widget.initial[k]??''};
 bool editingNumber=false;
 @override void dispose(){for(final c in fields.values)c.dispose();super.dispose();}
 @override Widget build(BuildContext context){
 String t(String a,String b)=>listText(context,a,b);
 Widget input(String k,String label,{bool numeric=false,int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:8),child:TextField(controller:fields[k],enabled:!widget.saving,maxLines:lines,keyboardType:numeric?TextInputType.number:TextInputType.text,inputFormatters:numeric?[FilteringTextInputFormatter.digitsOnly]:null,decoration:InputDecoration(labelText:label,isDense:true,border:const OutlineInputBorder())));
 Widget select(String k,String label,Map<String,String> options)=>Padding(padding:const EdgeInsets.only(bottom:8),child:DropdownButtonFormField<String>(value:options.containsKey(selections[k])?selections[k]:null,isExpanded:true,decoration:InputDecoration(labelText:label,isDense:true,border:const OutlineInputBorder()),items:[for(final e in options.entries)DropdownMenuItem(value:e.key,child:Text(e.value))],onChanged:widget.saving?null:(v)=>setState(()=>selections[k]=v??'')));
 return Directionality(textDirection:TextDirection.rtl,child:ListView(padding:const EdgeInsets.all(12),shrinkWrap:true,children:[
 if(!editingNumber) ListTile(dense:true,title:Text(t('شماره موتر','د موټر شمېره')),subtitle:Text(fields['number']!.text),trailing:IconButton(onPressed:widget.saving?null:()=>setState(()=>editingNumber=true),icon:const Icon(Icons.edit_outlined))) else input('number',t('شماره موتر','د موټر شمېره'),numeric:true),
 select('type',t('نوع موتر','د موټر ډول'),widget.types),input('wheels',t('تعداد تایر','د ټایرونو شمېر'),numeric:true),input('plate',t('نمبر پلیت','پلېټ نمبر')),select('ownership',t('نوع مالکیت','د ملکیت ډول'),widget.ownershipTypes),
 if(selections['ownership']!='company_owned'||(selections['owner']??'').isNotEmpty)select('owner',t('مالک','مالک'),widget.owners),
 Row(children:[Expanded(child:input('capacity',t('ظرفیت','ظرفیت'))),const SizedBox(width:8),Expanded(child:select('unit',t('واحد','واحد'),{'kg':t('کیلوگرام','کیلوګرام'),'ton':t('تن','ټن')}))]),
 select('status',t('وضعیت','حالت'),{'active':t('فعال','فعال'),'maintenance':t('ترمیم','ترمیم'),'inactive':t('غیرفعال','غیرفعال')}),
 ExpansionTile(title:Text(t('افزودن مشخصات تخنیکی و معلومات دیگر','تخنیکي او نور معلومات زیاتول')),children:[input('make',t('مارک','مارک')),input('model',t('مدل','ماډل')),input('year',t('سال ساخت (میلادی)','د جوړېدو کال'),numeric:true),input('chassis',t('نمبر شاسی','شاسي نمبر')),input('engine',t('نمبر انجن','انجن نمبر')),input('registeredAt',t('تاریخ ثبت','د ثبت نېټه')),input('notes',t('ملاحظات','یادښتونه'),lines:3)]),
 FilledButton(onPressed:widget.saving?null:()=>widget.onSave({...selections,for(final e in fields.entries)e.key:e.value.text}),child:Text(t('ذخیره','خوندي کول')))]));
 }
}
