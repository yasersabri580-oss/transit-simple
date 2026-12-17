import {parseMinor,parseAmount,formatMinor,normalizeDigits,currencies} from './numbers.mjs';
import {ledger,period,total} from './finance.mjs';
export const vehicleTypes=['tiller','trailer','tenWheel','sixWheel','fourWheel','containerTruck','tanker','other'];
export const cargoUnits=['sack','carton','piece','package','kg','ton'];
export const weightScale=6, quantityScale=6;
const text=v=>String(v??'').trim();
const digits=v=>normalizeDigits(v??'');
const personExists=(s,id)=>s.select('persons').some(p=>p.id===id);
const idValue=v=>v===null||v===undefined||v===''?null:Number(v);
export function historicalPerson(s,id){return s.snapshot.collections.persons.find(p=>p.tenant_id===s.snapshot.tenant_id&&p.id===id)}
export const typeLabel=(v,t)=>v?.vehicle_type_key?t('vt_'+v.vehicle_type_key):v?.vehicle_type??'';
export const unitLabel=(v,t)=>v.unit_key?t('unit_'+v.unit_key):v.unit;
export function saveVehicle(s,input,id=null){
const f=Object.fromEntries(['vehicle_number','plate_number','chassis_number','brand','model','vehicle_type','color','description'].map(k=>[k,text(input[k])]));
if(!f.vehicle_number&&!f.plate_number&&!f.chassis_number)throw Error('vehicleRequired');
f.vehicle_type_key=vehicleTypes.includes(input.vehicle_type_key)?input.vehicle_type_key:null;
if(f.vehicle_type_key)f.vehicle_type='';
f.owner_id=idValue(input.owner_id);
const old=id===null?null:s.select('vehicles').find(v=>v.id===id);
if(id!==null&&!old)throw Error('notFound');
if(f.owner_id!==null&&!personExists(s,f.owner_id)&&f.owner_id!==old?.owner_id)throw Error('personRequired');
const wheels=digits(input.wheel_count);if(wheels&&!/^\d+$/.test(wheels))throw Error('invalidData');
f.wheel_count=wheels?String(BigInt(wheels)):'';
return id===null?s.insert('vehicles',f):s.updateVehicle(id,f)
}
export function directExpenses(s,vehicleId,currency,from='',to=''){return period(ledger(s.snapshot,currency),from,to).filter(r=>r.kind==='expense'&&r.vehicle_id===vehicleId&&r.shipment_id==null&&r.trip_id==null)}
export const expenseTotal=rows=>total(rows,'expense');
function scaled(v,scale){try{const n=parseMinor(v,scale);if(n<0n)throw Error();return n.toString()}catch{throw Error('invalidNumber')}}
export function normalizeItem(input){
const item_name=text(input.item_name),unit=text(input.unit);
const unit_key=cargoUnits.includes(input.unit_key)?input.unit_key:null;
if(!item_name||(!unit&&!unit_key))throw Error('itemRequired');
return {item_name,unit:unit_key?'':unit,unit_key,quantity:scaled(input.quantity,quantityScale),total_weight:scaled(input.total_weight,weightScale),description:text(input.description)}
}
export function billTotals(bill,items){
const weight=items.reduce((n,i)=>n+BigInt(i.total_weight),0n);
const rate=BigInt(bill.rate_per_ton), divisor=10n**BigInt(weightScale);
// Rate is stored in currency minor units; round only the final result, half up.
return {weight,freight:(weight*rate+divisor/2n)/divisor}
}
export function billItems(s,bill){return s.select('waybill_items').filter(i=>i.waybill_id===(bill.logical_id??bill.id))}
export function saveWaybill(s,input,items,id=null){
const old=id===null?null:s.select('waybills').find(b=>b.id===id);
if(id!==null&&!old)throw Error('notFound');
const person_id=idValue(input.person_id),driver_id=idValue(input.driver_id);
if(!personExists(s,person_id)||(!personExists(s,driver_id)&&!(old&&driver_id===old.driver_id&&driver_id!==null)))throw Error('personRequired');
const document_date=text(input.document_date),date=new Date(document_date+'T00:00:00Z');
if(!/^\d{4}-\d{2}-\d{2}$/.test(document_date)||!Number.isFinite(date.getTime())||date.toISOString().slice(0,10)!==document_date)throw Error('invalidDate');
const currency=input.currency;if(!currencies.includes(currency))throw Error('invalidData');
let rate;try{rate=parseAmount(input.rate_per_ton,currency);if(rate<0n)throw Error()}catch{throw Error('invalidAmount')}
const number=digits(input.display_number);let display_number;
if(!old&&number){if(!/^\d+$/.test(number)||!Number.isSafeInteger(Number(number)))throw Error('invalidNumber');display_number=Number(number)}
const f={person_id,driver_id,document_date,currency,rate_per_ton:rate.toString(),...Object.fromEntries(['origin','destination','terms','description'].map(k=>[k,text(input[k])]))};
if(display_number!==undefined)f.display_number=display_number;
if(!Array.isArray(items)||!items.length)throw Error('itemRequired');
return s.saveWaybill(id,f,items.map(normalizeItem))
}
export const billWeight=n=>formatMinor(n,weightScale);
export const itemQuantity=n=>formatMinor(n,quantityScale);
export function quantityGroups(items){const groups=new Map();for(const row of items){const key=row.unit_key?'key:'+row.unit_key:'custom:'+row.unit;const prev=groups.get(key);groups.set(key,{unit:row.unit,unit_key:row.unit_key,quantity:(prev?.quantity??0n)+BigInt(row.quantity)})}return [...groups.values()]}
export const sortBills=rows=>[...rows].sort((a,b)=>(b.initial_order??b.id)-(a.initial_order??a.id));
