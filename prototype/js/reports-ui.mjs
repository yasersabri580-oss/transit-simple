import {moneyReport,goodsReport,movementsReport,documentsReport} from './reports.mjs';
import {categoryName,status} from './finance.mjs';
import {historicalPerson,unitLabel,itemQuantity,billItems,billTotals,billWeight} from './transport.mjs';
import {entryWeight,entryItems,historical} from './cargo.mjs';
import {normalizeDigits,displayCode,formatAmount} from './numbers.mjs';
import {esc,btn,field,select,search,empty,showDialog} from './ui.mjs';
export function createReportScreens(s,t,financial,transport,cargo){
 const types=['statement','cashboxes','income','expense','goods','transfers','deliveries','originReport','waybills'];
 let prefs={type:'cashboxes',person:'',category:'',scope:'all',ref:'',from:'',to:'',search:''};
 const tr=k=>esc(t(k)),n=v=>'<bdi>'+esc(v)+'</bdi>',qty=v=>n(itemQuantity(v)),money=(v,c=s.prefs.currency)=>financial.money(v,c);
 const name=id=>historicalPerson(s,id)?.name??'';
 const caption=(k,v)=>'<div class="metric"><small>'+tr(k)+'</small><strong>'+v+'</strong></div>';
 const selectField=(id,k,options,value)=>'<div class="field"><label for="'+id+'">'+tr(k)+'</label>'+select(id,t(k),options,value)+'</div>';
 const options=(rows,label,id='id')=>[['',t('all')],...rows.map(r=>[String(r[id]),label(r)])];
 const people=()=>options(s.select('persons'),p=>p.name+' · '+displayCode('P',p.display_number??p.id));
 const normalize=x=>normalizeDigits(String(x??'')).toLowerCase();
 const matches=(...xs)=>!prefs.search||xs.some(x=>normalize(x).includes(normalize(prefs.search)));
 const category=id=>categoryName(s.select('financial_categories').find(c=>c.id===id),t);
 const range=()=>prefs.from||prefs.to?n((prefs.from||'…')+' — '+(prefs.to||'…')):tr('allPeriod');
 const rowsHtml=rows=>rows.length?rows.join(''):empty(t('noResults'));
 const link=(href,label)=>'<a class="btn" href="'+esc(href)+'">'+tr(label)+'</a>';
 function page(){return '<div class="heading"><h1>'+tr('reports')+'</h1></div><section class="card stack"><div class="filter-grid">'+selectField('report-type','reportType',types.map(k=>[k,t(k)]),prefs.type)+ '<div class="field" id="report-currency-wrap"><label for="currency">'+tr('currency')+'</label>'+financial.currencySelect()+'</div>'+selectField('report-person','person',people(),prefs.person)+selectField('report-scope','reportScope',['all','general','vehicle','entry'].map(k=>[k,t('scope_'+k)]),prefs.scope)+ '<div id="report-ref-wrap"></div><div id="report-category-wrap"></div>'+field('report-from',t('from'),prefs.from,'date')+field('report-to',t('to'),prefs.to,'date')+'</div>'+search('report-search',t('search'))+'<div class="form-actions">'+btn(t('preview'),'id="report-preview"','primary')+btn(t('clearFilters'),'id="report-clear"')+'</div></section><div id="report-result" class="stack"></div>'}
 function bind(){
 const $=id=>document.getElementById(id),root=$('report-result'),type=$('report-type'),person=$('report-person'),scope=$('report-scope'),from=$('report-from'),to=$('report-to'),query=$('report-search'),currency=s.prefs.currency;
 query.value=prefs.search;
 let preview='',data=[],moves=[];
 function refresh(){
  const k=prefs.type,c=s.prefs.currency,personId=prefs.person?Number(prefs.person):null,refId=prefs.ref?Number(prefs.ref):null;
  const financialKind=['statement','cashboxes','income','expense'].includes(k),catKind=['income','expense'].includes(k),docs=['waybills','originReport'].includes(k);
  $('report-currency-wrap').hidden=!financialKind&&k!=='waybills';
  person.closest('.field').hidden=!['statement','goods','transfers','deliveries','originReport','waybills'].includes(k);
  scope.closest('.field').hidden=k!=='expense';from.closest('.field').hidden=k==='goods';
  $('report-category-wrap').hidden=!catKind;$('report-ref-wrap').hidden=k!=='expense'||!['vehicle','entry'].includes(prefs.scope);
  if(prefs.from&&prefs.to&&prefs.from>prefs.to&&k!=='goods'){root.innerHTML='<p class="error" role="alert">'+tr('invalidDate')+'</p>';preview='';$('report-preview').disabled=true;return}
  let summary='',body='',plain='',hasRows=false;data=[];moves=[];
  if(financialKind){
   if(k==='statement'&&personId==null){root.innerHTML=empty(t('personRequired'));preview='';$('report-preview').disabled=true;return}
   const a=moneyReport(s,{currency:c,kind:k,personId,categoryId:prefs.category?Number(prefs.category):null,scope:prefs.scope,refId,from:prefs.from,to:prefs.to});
   let rows=a.rows.filter(r=>matches(r.description,name(r.person_id),category(r.category_id),r.transaction_date,t(r.kind),formatAmount(r.amount,c)));
   let metrics=k==='statement'?[['periodOpening',a.opening],['received',a.totals.receive],['paid',a.totals.payment],['personBalance',a.ending]]:k==='cashboxes'?[['periodOpening',a.opening],['addition',a.totals.addition],['receive',a.totals.receive],['payment',a.totals.payment],['income',a.totals.income],['expense',a.totals.expense],['balance',a.ending]]:[['total',a.totals[k]]];
   summary='<section class="card summary">'+metrics.map(([key,v])=>caption(key,money(v)+(k==='statement'&&['periodOpening','personBalance'].includes(key)?' <small>'+tr(status(v))+'</small>':''))).join('')+'</section>';
   if(catKind&&a.categories.length)summary+='<section class="card stack">'+a.categories.map(([id,v])=>'<div class="statement-row"><strong>'+esc(category(id))+'</strong>'+money(v)+'</div>').join('')+'</section>';
   body=financial.rowList(rows,k==='statement'?'person':'cash');if(prefs.search)summary+='<p class="muted">'+tr('reportSearchNote')+'</p>';hasRows=rows.length>0;
   plain=rowsHtml(rows.map(r=>'<div class="statement-row">'+n(r.transaction_date)+'<strong>'+tr(r.kind)+' '+esc(name(r.person_id)||category(r.category_id))+'</strong>'+money(r.amount)+'<span>'+esc(r.description)+'</span>'+(!catKind?'<small>'+tr('after')+': '+money(k==='statement'?r.personAfter:r.cashAfter)+'</small>':'')+'</div>'));
  }else if(k==='goods'){
   const rows=goodsReport(s,personId,prefs.to).filter(r=>matches(r.person.name,r.item_name,unitLabel(r,t)));hasRows=rows.length>0;
   const line=r=>'<div class="card stack"><strong>'+esc(r.person.name)+' · '+esc(r.item_name)+' · '+esc(unitLabel(r,t))+'</strong><div class="summary">'+[['receivedGoods',r.received],['transfers',r.transferred],['deliveries',r.delivered],['remaining',r.remaining]].map(([key,v])=>caption(key,qty(v))).join('')+'</div></div>';
   plain=rowsHtml(rows.map(line));body=rowsHtml(rows.map(r=>line(r)+link('#shipments/'+r.person.id,'traderDossier')));
  }else if(k==='transfers'||k==='deliveries'){
   const rows=movementsReport(s,personId,k==='transfers'?'transfer':'delivery',prefs.from,prefs.to).filter(r=>matches(r.person.name,r.item_name,r.description,unitLabel(r,t)));moves=rows;hasRows=rows.length>0;
   const line=r=>'<div class="statement-row"><strong>'+esc(r.person.name)+' · '+esc(r.item_name)+'</strong>'+qty(r.quantity)+' '+esc(unitLabel(r,t))+' '+n(r.movement_date)+'<span>'+esc(r.description)+'</span></div>';
   plain=rowsHtml(rows.map(line));body=rowsHtml(rows.map((r,i)=>'<section class="card stack">'+line(r)+'<div class="form-actions">'+btn(t('edit'),'data-movement-edit="'+i+'"')+btn(t('delete'),'data-movement-delete="'+i+'"')+link('#shipments/'+r.person.id,'traderDossier')+'</div></section>'));
  }else if(docs){
   data=documentsReport(s,k,personId,prefs.from,prefs.to,k==='waybills'?c:'').filter(r=>matches(name(r.person_id),name(r.driver_id),r.display_number,r.origin,r.destination,r.description,...(k==='waybills'?billItems(s,r):entryItems(s,r)).flatMap(x=>[x.item_name,x.iranian_vehicle_plate,x.iranian_vehicle_chassis]),k==='originReport'?historical(s,'vehicles',r.vehicle_id)?.vehicle_number:''));hasRows=data.length>0;
   const line=r=>'<div class="statement-row"><strong>'+n(r.display_number)+' · '+esc(name(r.person_id))+'</strong>'+n(r.document_date??r.entry_date)+'<span>'+ (k==='waybills'?esc(r.origin)+' — '+esc(r.destination)+' · '+n(billWeight(billTotals(r,billItems(s,r)).weight))+' · '+money(billTotals(r,billItems(s,r)).freight,r.currency):n(billWeight(entryWeight(s,r))))+'</span></div>';
   plain=rowsHtml(data.map(line));body=rowsHtml(data.map((r,i)=>'<section class="card stack">'+line(r)+'<div class="form-actions">'+btn(t('preview'),'data-report-document="'+i+'"')+link(k==='waybills'?'#waybills/'+r.logical_id:'#shipments/'+r.person_id+'/entry/'+r.logical_id,'details')+'</div></section>'));
  }
  root.innerHTML=summary+body;financial.bindRows(root);root.querySelectorAll('[data-movement-edit]').forEach(b=>b.onclick=()=>cargo.editMovement(moves[Number(b.dataset.movementEdit)]));root.querySelectorAll('[data-movement-delete]').forEach(b=>b.onclick=()=>cargo.deleteMovement(moves[Number(b.dataset.movementDelete)]));root.querySelectorAll('[data-report-document]').forEach(b=>b.onclick=()=>{const r=data[Number(b.dataset.reportDocument)];if(k==='waybills')transport.previewBill(r);else cargo.previewOrigin(r)});
  preview='<section class="document stack">'+financial.previewHeader()+'<h2>'+tr(k)+'</h2>'+(personId!=null?'<p>'+esc(name(personId))+'</p>':'')+(financialKind||k==='waybills'?'<p>'+tr('currency')+': '+tr(c)+'</p>':'')+'<p>'+tr('period')+': '+(k==='goods'?prefs.to?n(prefs.to):tr('allPeriod'):range())+'</p>'+summary+plain+'</section>';
  $('report-preview').disabled=false;
 }
 function dependent(){
  const cat=['income','expense'].includes(prefs.type)?s.select('financial_categories').filter(r=>r.type===prefs.type):[];
  $('report-category-wrap').innerHTML=selectField('report-category','category',options(cat,r=>category(r.id)),prefs.category);
  const rr=prefs.scope==='vehicle'?options(s.select('vehicles'),r=>[r.vehicle_number,r.plate_number,r.chassis_number].filter(Boolean).join(' · ')):options(s.select('shipments'),r=>r.display_number+' · '+name(r.person_id),'logical_id');
  $('report-ref-wrap').innerHTML=selectField('report-ref',prefs.scope==='vehicle'?'vehicles':'shipments',rr,prefs.ref);
  $('report-category').onchange=e=>{prefs.category=e.target.value;refresh()};$('report-ref').onchange=e=>{prefs.ref=e.target.value;refresh()};
 }
 type.onchange=e=>{prefs.type=e.target.value;prefs.category='';prefs.scope='all';prefs.ref='';prefs.person='';person.value='';scope.value='all';dependent();refresh()};
 person.onchange=e=>{prefs.person=e.target.value;refresh()};scope.onchange=e=>{prefs.scope=e.target.value;prefs.ref='';dependent();refresh()};
 from.onchange=e=>{prefs.from=e.target.value;refresh()};to.onchange=e=>{prefs.to=e.target.value;refresh()};query.oninput=e=>{prefs.search=e.target.value;refresh()};
 $('report-clear').onclick=()=>{prefs={...prefs,person:'',category:'',scope:'all',ref:'',from:'',to:'',search:''};person.value='';scope.value='all';from.value='';to.value='';query.value='';dependent();refresh()};
 $('report-preview').onclick=()=>{if(preview)showDialog(t('preview'),preview,t('close'))};dependent();refresh();
 }
 return {page,bind};
}
