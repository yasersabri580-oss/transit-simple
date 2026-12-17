import {normalizeItem,cargoUnits} from './transport.mjs';
import {parseMinor} from './numbers.mjs';
import {ledger,period} from './finance.mjs';
const text=v=>String(v??'').trim();
const id=v=>Number(v);
const date=v=>{const d=new Date(v+'T00:00:00Z');if(!/^\d{4}-\d{2}-\d{2}$/.test(v)||!Number.isFinite(d.getTime())||d.toISOString().slice(0,10)!==v)throw Error('invalidDate');return v};
export const entryItems=(s,e)=>s.select('shipment_items').filter(i=>i.shipment_id===e.logical_id&&i.shipment_revision_id===e.id);
export const entries=(s,p)=>s.select('shipments').filter(e=>p==null||e.person_id===p).sort((a,b)=>b.initial_order-a.initial_order);
export const historical=(s,table,key,logical=false)=>{const snap=s.snapshot;return snap.collections[table].filter(x=>x.tenant_id===snap.tenant_id&&(logical?x.logical_id:x.id)===key).sort((a,b)=>b.id-a.id)[0]};
export const entryWeight=(s,e)=>entryItems(s,e).reduce((n,r)=>n+BigInt(r.total_weight),0n);
export const goodsKey=(tenant,person,row)=>JSON.stringify([tenant,person,text(row.item_name),row.unit_key?['predefined',row.unit_key]:['custom',text(row.unit)]]);
const identity=r=>({item_name:text(r.item_name),unit:r.unit_key?'':text(r.unit),unit_key:r.unit_key??null});
export function saveEntry(s,input,items,revision=null){
const old=revision===null?null:s.select('shipments').find(e=>e.id===revision);
if(revision!==null&&!old)throw Error('notFound');
const person_id=id(input.person_id),waybill_id=id(input.waybill_id),vehicle_id=id(input.vehicle_id);
if(!s.select('persons').some(p=>p.id===person_id))throw Error('personRequired');
if(!s.select('waybills').some(b=>b.logical_id===waybill_id&&b.person_id===person_id)&&!(old&&old.person_id===person_id&&old.waybill_id===waybill_id))throw Error('waybillRequired');
if(!s.select('vehicles').some(v=>v.id===vehicle_id)&&!(old&&old.vehicle_id===vehicle_id))throw Error('vehicleRequired');
if(!Array.isArray(items)||!items.length)throw Error('itemRequired');
return s.saveShipment(revision,{person_id,waybill_id,vehicle_id,entry_date:date(input.entry_date),description:text(input.description)},items.map(r=>({...normalizeItem(r),iranian_vehicle_plate:text(r.iranian_vehicle_plate),iranian_vehicle_chassis:text(r.iranian_vehicle_chassis)})))}
export function goodsSummary(s,p,to=''){
const out=new Map(),tenant=s.snapshot.tenant_id;
const get=r=>{const key=goodsKey(tenant,p,r);if(!out.has(key))out.set(key,{key,...identity(r),received:0n,transferred:0n,delivered:0n,remaining:0n});return out.get(key)};
for(const e of entries(s,p).filter(e=>!to||e.entry_date<=to))for(const row of entryItems(s,e))get(row).received+=BigInt(row.quantity);
for(const r of s.select('cargo_movements').filter(r=>r.person_id===p&&(!to||r.movement_date<=to))){const g=get(r);g[r.type==='transfer'?'transferred':'delivered']+=BigInt(r.quantity)}
for(const g of out.values())g.remaining=g.received-g.delivered;
return [...out.values()]}
export function knownGoods(s,p){
const snap=s.snapshot,tenant=snap.tenant_id;if(!s.select('persons').some(r=>r.id===p))return [];
const ids=new Set(snap.collections.shipments.filter(r=>r.tenant_id===tenant&&r.person_id===p).map(r=>r.id));
const out=new Map(goodsSummary(s,p).map(r=>[r.key,r]));
for(const r of [...snap.collections.shipment_items.filter(r=>r.tenant_id===tenant&&ids.has(r.shipment_revision_id)),...snap.collections.cargo_movements.filter(r=>r.tenant_id===tenant&&r.person_id===p)]){const key=goodsKey(tenant,p,r);if(!out.has(key))out.set(key,{key,...identity(r)})}
return [...out.values()]}
export function saveMovement(s,p,type,input,revision=null){
if(!['transfer','delivery'].includes(type)||!s.select('persons').some(r=>r.id===p))throw Error('invalidData');
const old=revision===null?null:s.select('cargo_movements').find(r=>r.id===revision&&r.person_id===p&&r.type===type);
if(revision!==null&&!old)throw Error('notFound');
const item=knownGoods(s,p).find(r=>r.key===input.key);if(!item)throw Error('itemRequired');
let quantity;try{const n=parseMinor(input.quantity,6);if(n<0n)throw Error();quantity=n.toString()}catch{throw Error('invalidNumber')}
const f={person_id:p,type,...identity(item),quantity,movement_date:date(input.movement_date),description:text(input.description)};
return revision===null?s.insert('cargo_movements',{...f,is_voided:false}):s.revise('cargo_movements',revision,f)}
export const movementRows=(s,p,type,from='',to='')=>s.select('cargo_movements').filter(r=>r.person_id===p&&r.type===type&&(!from||r.movement_date>=from)&&(!to||r.movement_date<=to)).sort((a,b)=>b.movement_date.localeCompare(a.movement_date)||b.initial_order-a.initial_order);
export const entryExpenses=(s,id,c,from='',to='')=>period(ledger(s.snapshot,c),from,to).filter(r=>r.kind==='expense'&&r.shipment_id===id&&r.vehicle_id==null&&r.trip_id==null);
export const tradersWithEntries=s=>s.select('persons').filter(p=>entries(s,p.id).length);
