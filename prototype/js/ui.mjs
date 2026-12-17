const paths={filter:'M4 7h16M7 12h10M10 17h4',back:'M9 18l6-6-6-6',home:'M3 10 12 3l9 7v11h-6v-7H9v7H3z',persons:'M16 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2 M10 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8 M20 21v-2a4 4 0 0 0-3-4',receive:'M12 3v14m-6-6 6 6 6-6M4 21h16',payment:'M12 21V7m-6 6 6-6 6 6M4 3h16',cashboxes:'M3 6h17v14H3z M3 6l15-3v3 M15 11h6v5h-6z',income:'M3 17l6-6 4 4 8-9m-6 0h6v6',expense:'M3 7l6 6 4-4 8 9m-6 0h6v-6',vehicles:'M2 5h13v12H2z M15 9h4l3 4v4h-7 M5 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4 M19 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4',waybills:'M5 3h10l4 4v14H5z M14 3v5h5 M8 12h8 M8 16h8',shipments:'M3 8l9-5 9 5v9l-9 5-9-5z M3 8l9 5 9-5 M12 13v9',reports:'M4 3v18h17 M8 17v-5 M13 17V8 M18 17V5',company:'M4 21V6l8-3 8 3v15 M2 21h20 M8 9h1m6 0h1m-8 4h1m6 0h1m-5 8v-4h2v4',more:'M4 12h.1 M12 12h.1 M20 12h.1',close:'M6 6l12 12M18 6 6 18',empty:'M3 12h5l2 4h4l2-4h5v8H3z M3 12l3-8h12l3 8',search:'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14 M16 16l5 5'};
export function icon(name){return '<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="'+(paths[name]||paths.empty)+'"/></svg>'}
export const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
export const btn=(label,attrs='',kind='')=>'<button class="btn '+kind+'" '+attrs+'>'+esc(label)+'</button>';
export const field=(id,label,value='',type='text')=>'<div class="field"><label for="'+id+'">'+esc(label)+'</label><input id="'+id+'" name="'+id+'" type="'+type+'" value="'+esc(value)+'"></div>';
export const numericInput=(id,label,value='')=>'<div class="field"><label for="'+id+'">'+esc(label)+'</label><input class="numeric" inputmode="decimal" id="'+id+'" name="'+id+'" value="'+esc(value)+'"></div>';
export const select=(id,label,options,value)=>'<select id="'+id+'" aria-label="'+esc(label)+'">'+options.map(([k,v])=>'<option value="'+esc(k)+'" '+(k===value?'selected':'')+'>'+esc(v)+'</option>').join('')+'</select>';
export const search=(id,label)=>'<div class="search">'+icon('search')+'<input type="search" id="'+id+'" aria-label="'+esc(label)+'" placeholder="'+esc(label)+'"></div>';
export const empty=(title,detail='')=>'<div class="empty">'+icon('empty')+'<strong>'+esc(title)+'</strong>'+(detail?'<p>'+esc(detail)+'</p>':'')+'</div>';
export const logo=(url)=>'<span class="logo">'+(url?'<img alt="" src="'+esc(url)+'">':icon('vehicles'))+'</span>';
export const rowCard=(title,subtitle,amount='',kind='')=>'<article class="card row-card"><div><strong>'+esc(title)+'</strong><div class="muted">'+esc(subtitle)+'</div></div><bdi class="'+kind+'">'+esc(amount)+'</bdi></article>';
export const personCard=(name,phone,code)=>rowCard(name,phone,code);
export const transactionCard=(title,description,amount,kind)=>rowCard(title,description,amount,kind);
export const tabs=(items,selected)=>'<div class="tabs" role="tablist">'+items.map(([k,v])=>btn(v,'type="button" role="tab" data-tab="'+esc(k)+'" aria-selected="'+(k===selected)+'"')).join('')+'</div>';
export function showDialog(title,body,closeLabel,sheet=false){const d=document.querySelector('#modal');if(d.open)d.close();d.className=sheet?'sheet':'';d.innerHTML='<div class="dialog-head"><h2 id="dialog-title">'+esc(title)+'</h2>'+btn(closeLabel,'type="button" data-close')+'</div>'+body;d.setAttribute('aria-labelledby','dialog-title');d.querySelector('[data-close]').onclick=()=>d.close();d.showModal();return d}
export function confirmDialog(t,message,action){const d=showDialog(t('confirm'),'<p>'+esc(message)+'</p><div class="form-actions">'+btn(t('delete'),'type="button" data-confirm','danger')+btn(t('cancel'),'type="button" data-cancel')+'</div>',t('close'));d.querySelector('[data-cancel]').onclick=()=>d.close();d.querySelector('[data-confirm]').onclick=()=>{d.close();action()}}
export function contextMenu(t,items){const d=showDialog(t('menu'),'<div class="menu">'+items.map(([id,label])=>btn(label,'type="button" data-item="'+esc(id)+'"')).join('')+'</div>',t('close'),true);return d}
let timer;export function toast(message){const el=document.querySelector('#toast');el.textContent=message;clearTimeout(timer);timer=setTimeout(()=>{el.textContent=''},4000)}

// One searchable picker, with the original select as the canonical stored ID.
// The popup never auto-selects a person just because the name matches.
export function enhancePicker(root, searchId, selectId, t){
 const input=root.querySelector('#'+searchId), native=root.querySelector('#'+selectId);
 if(!input||!native)return;
 const field=native.closest('.field'), searchBox=input.closest('.search');
 const label=field.querySelector('label');
 const trigger=document.createElement('button');trigger.type='button';trigger.id=selectId+'-trigger';trigger.className='picker-trigger';trigger.setAttribute('aria-expanded','false');trigger.setAttribute('aria-controls',selectId+'-options');
 if(label){label.htmlFor=trigger.id;label.id=selectId+'-label';trigger.setAttribute('aria-labelledby',label.id+' '+trigger.id)}
 const panel=document.createElement('div');panel.className='picker-panel';panel.hidden=true;panel.id=selectId+'-options';
 const list=document.createElement('div');list.className='picker-list';
 input.oninput=null;input.value='';panel.append(searchBox,list);field.classList.add('picker');field.append(trigger,panel);native.hidden=true;
 const update=()=>{trigger.textContent=native.selectedOptions[0]?.textContent||t('choose');trigger.title=trigger.textContent};
 const normalize=x=>String(x).replace(/[۰-۹]/g,c=>String('۰۱۲۳۴۵۶۷۸۹'.indexOf(c))).replace(/[٠-٩]/g,c=>String('٠١٢٣٤٥٦٧٨٩'.indexOf(c))).toLowerCase();
 const populate=()=>{const query=normalize(input.value);list.replaceChildren();for(const option of native.options){if(option.value&&query&&!normalize(option.textContent).includes(query))continue;const b=document.createElement('button');b.type='button';b.className='picker-option';b.dataset.value=option.value;b.textContent=option.textContent;if(option.value===native.value)b.setAttribute('aria-current','true');b.onclick=()=>{native.value=option.value;native.dispatchEvent(new Event('change',{bubbles:true}));close(true)};list.append(b)}if(!list.querySelector('[data-value]:not([data-value=""])')){const msg=document.createElement('small');msg.textContent=t('noResults');list.append(msg)}};
 const close=focus=>{panel.hidden=true;trigger.setAttribute('aria-expanded','false');if(focus)trigger.focus()};
 const open=()=>{input.value='';populate();panel.hidden=false;trigger.setAttribute('aria-expanded','true');input.focus()};
 trigger.onclick=()=>panel.hidden?open():close(true);input.addEventListener('input',populate);native.addEventListener('change',update);field.addEventListener('keydown',e=>{if(e.key==='Escape'&&!panel.hidden){e.stopPropagation();e.preventDefault();close(true)}else if(e.key==='ArrowDown'&&e.target===input){e.preventDefault();list.querySelector('button')?.focus()}});field.addEventListener('focusout',e=>{if(e.relatedTarget&&!field.contains(e.relatedTarget))close(false)});update();
}
