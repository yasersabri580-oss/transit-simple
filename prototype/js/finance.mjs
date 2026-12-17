import {parseAmount, currencies} from './numbers.mjs';
import {activeRecords} from './store.mjs';
export const kinds=['receive','payment','addition','income','expense'];
export const tableFor={receive:'person_transactions',payment:'person_transactions',addition:'cashbox_additions',income:'incomes',expense:'expenses'};
export function today(){const d=new Date();return [d.getFullYear(),String(d.getMonth()+1).padStart(2,'0'),String(d.getDate()).padStart(2,'0')].join('-')}
export const status=n=>n>0n?'debtor':n<0n?'creditor':'settled';
export const signed=r=>['payment','expense'].includes(r.kind)?-BigInt(r.amount):BigInt(r.amount);
export const compare=(a,b)=>a.transaction_date.localeCompare(b.transaction_date)||a.initial_order-b.initial_order;
export function ledger(s,currency){const active=t=>activeRecords(s,t);const boxes=new Map(active('cashboxes').map(r=>[r.id,r.currency]));let cash=0n;const people=new Map();return [...active('person_transactions').map(r=>({...r,kind:r.type,table:'person_transactions'})),...active('cashbox_additions').map(r=>({...r,currency:boxes.get(r.cashbox_id),kind:'addition',table:'cashbox_additions'})),...active('incomes').map(r=>({...r,kind:'income',table:'incomes'})),...active('expenses').map(r=>({...r,kind:'expense',table:'expenses'}))].filter(r=>r.currency===currency).sort(compare).map(r=>{cash+=signed(r);let personAfter=null;if(r.table==='person_transactions'){personAfter=(people.get(r.person_id)??0n)-signed(r);people.set(r.person_id,personAfter)}return {...r,cashAfter:cash,personAfter}})}
export const total=(rows,kind)=>rows.filter(r=>r.kind===kind).reduce((a,r)=>a+BigInt(r.amount),0n);
export const cashBalance=rows=>rows.at(-1)?.cashAfter??0n;
export const personBalance=rows=>rows.at(-1)?.personAfter??0n;
export function personRows(rows,id){return rows.filter(r=>r.table==='person_transactions'&&r.person_id===id)}
export function period(rows,from='',to=''){return rows.filter(r=>(!from||r.transaction_date>=from)&&(!to||r.transaction_date<=to))}
export const categoryName=(r,t)=>r?.system_key?t('cat_'+r.system_key):r?.name??'';
export function savePerson(store,fields,id=null){if(!String(fields.name??'').trim())throw Error('personRequired');const f={name:fields.name,phone:fields.phone??'',address:fields.address??'',description:fields.description??''};if(fields.display_number!==undefined){if(!Number.isSafeInteger(fields.display_number)||fields.display_number<0)throw Error('invalidData');f.display_number=fields.display_number}return id===null?store.insert('persons',f):store.updatePerson(id,f)}
export function saveCategory(store,type,name){if(!['income','expense'].includes(type)||!String(name??'').trim())throw Error('categoryRequired');return store.insert('financial_categories',{type,name,icon:null})}
export function saveOperation(store,kind,fields,id=null,refs={}){const table=tableFor[kind];if(!table)throw Error('invalidData');const currency=fields.currency;if(!currencies.includes(currency))throw Error('invalidData');let amount;try{amount=parseAmount(fields.amount,currency);if(amount<=0n)throw Error()}catch{throw Error('invalidAmount')}
const date=fields.transaction_date;const d=new Date(date+'T00:00:00Z');if(!/^\d{4}-\d{2}-\d{2}$/.test(date)||!Number.isFinite(d.getTime())||d.toISOString().slice(0,10)!==date)throw Error('invalidDate');
const description=String(fields.description??'');const f={amount:amount.toString(),description,transaction_date:date};const old=id===null?null:store.select(table).find(r=>r.id===id);if(id!==null&&!old)throw Error('notFound');
if(table==='person_transactions'){if(!description.trim())throw Error('descriptionRequired');const person_id=Number(fields.person_id);if(!store.select('persons').some(r=>r.id===person_id))throw Error('personRequired');if(old&&old.type!==kind)throw Error('invalidData');Object.assign(f,{person_id,type:kind,currency})}
else if(kind==='addition'){const box=store.select('cashboxes').find(r=>r.currency===currency);if(!box)throw Error('invalidData');f.cashbox_id=box.id}
else{const category_id=Number(fields.category_id);if(!store.select('financial_categories').some(r=>r.id===category_id&&r.type===kind))throw Error('categoryRequired');Object.assign(f,{category_id,currency});if(kind==='expense'){const source=old??refs;if(!old&&source.vehicle_id!=null&&!store.select('vehicles').some(v=>v.id===source.vehicle_id))throw Error('notFound');if(!old&&source.shipment_id!=null&&(!store.select('shipments').some(v=>v.logical_id===source.shipment_id)||source.vehicle_id!=null||source.trip_id!=null))throw Error('notFound');for(const key of ['vehicle_id','shipment_id','trip_id'])f[key]=source[key]??null}}
return id===null?store.insert(table,f):store.revise(table,id,f)}
