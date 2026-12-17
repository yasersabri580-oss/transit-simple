import {ledger,period,total,cashBalance,personRows,personBalance} from './finance.mjs';
import {goodsSummary,movementRows,entries} from './cargo.mjs';
export function moneyReport(s,{currency,kind='cashboxes',personId=null,categoryId=null,scope='all',refId=null,from='',to=''}){
 let all=ledger(s.snapshot,currency);
 if(kind==='statement')all=personRows(all,personId);
 if(kind==='income'||kind==='expense')all=all.filter(r=>r.kind===kind);
 if(kind==='expense'){
  if(scope==='vehicle')all=all.filter(r=>r.vehicle_id!=null&&r.shipment_id==null&&r.trip_id==null&&(refId==null||r.vehicle_id===refId));
  if(scope==='entry')all=all.filter(r=>r.shipment_id!=null&&r.vehicle_id==null&&r.trip_id==null&&(refId==null||r.shipment_id===refId));
  if(scope==='general')all=all.filter(r=>r.vehicle_id==null&&r.shipment_id==null&&r.trip_id==null);
 }
 if(categoryId!=null&&['income','expense'].includes(kind))all=all.filter(r=>r.category_id===categoryId);
 const rows=period(all,from,to),before=from?all.filter(r=>r.transaction_date<from):[],through=to?all.filter(r=>r.transaction_date<=to):all;
 const balance=kind==='statement'?personBalance:cashBalance;
 const categories=new Map();for(const row of rows){if(row.category_id!=null)categories.set(row.category_id,(categories.get(row.category_id)??0n)+BigInt(row.amount))}
 return {rows,opening:balance(before),ending:balance(through),totals:Object.fromEntries(['receive','payment','addition','income','expense'].map(k=>[k,total(rows,k)])),categories:[...categories]};
}
export const goodsReport=(s,personId,to='')=>s.select('persons').filter(p=>personId==null||p.id===personId).flatMap(p=>goodsSummary(s,p.id,to).map(g=>({...g,person:p})));
export const movementsReport=(s,personId,type,from='',to='')=>s.select('persons').filter(p=>personId==null||p.id===personId).flatMap(p=>movementRows(s,p.id,type,from,to).map(row=>({...row,person:p}))).sort((a,b)=>b.movement_date.localeCompare(a.movement_date)||b.initial_order-a.initial_order);
export const documentsReport=(s,kind,personId,from='',to='',currency='')=>(kind==='waybills'?s.select('waybills'):entries(s)).filter(r=>(personId==null||r.person_id===personId)&&(!from||(r.document_date??r.entry_date)>=from)&&(!to||(r.document_date??r.entry_date)<=to)&&(kind!=='waybills'||!currency||r.currency===currency));
