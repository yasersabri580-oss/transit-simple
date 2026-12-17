"""Render Transit Simple's actual static files locally in Chromium; no Node/build needed."""
import argparse, shutil, re, json
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent
# Offline browser harness: exact module bodies, no network requests.
# Only imports/exports are linked in memory; storage is sandbox-local.
MODULES = ['numbers','store','finance','transport','cargo','i18n','ui','financial-ui','transport-ui','cargo-ui','reports','reports-ui','app']
def bundle(source):
    chunks=['window.__localModules = {};', "Object.defineProperty(window,'localStorage',{configurable:true,value:(()=>{const m=new Map();return {getItem:k=>m.get(k)??null,setItem:(k,v)=>m.set(k,String(v)),removeItem:k=>m.delete(k),clear:()=>m.clear()}})()});"]
    for name in MODULES:
        code=(source/'js'/f'{name}.mjs').read_text()
        code=re.sub(r"import\s*\{([^}]+)\}\s*from\s*['\"]\./([^'\"]+)\.mjs['\"];?",lambda m:'const {'+m[1]+'}=window.__localModules['+json.dumps(m[2])+'];',code)
        exports=re.findall(r'\bexport\s+(?:const|let|function|class)\s+([A-Za-z_$][\w$]*)',code)
        code=re.sub(r'\bexport\s+','',code)
        chunks.append('window.__localModules['+json.dumps(name)+']=(()=>{\n'+code+'\nreturn {'+','.join(exports)+'};\n})();')
    return '\n'.join(chunks)
def local_html(source):
    html=(source/'index.html').read_text()
    html=re.sub(r'<link[^>]*href="[^"]*app\.css"[^>]*>',lambda _: '<style>'+ (source/'css/app.css').read_text()+'</style>',html)
    return re.sub(r'<script[^>]*src="[^"]*app\.mjs"[^>]*></script>','',html)


SEED = '''async () => {
  const {createStore} = window.__localModules['store'];
  const {savePerson,saveOperation} = window.__localModules['finance'];
  const {saveVehicle,saveWaybill} = window.__localModules['transport'];
  const {saveEntry,saveMovement,knownGoods} = window.__localModules['cargo'];
  const s=createStore(localStorage);const now=new Date();const date=[now.getFullYear(),String(now.getMonth()+1).padStart(2,'0'),String(now.getDate()).padStart(2,'0')].join('-');
  s.saveCompany({name:'شرکت ترانسپورتی احمدی',owner_name:'احمد',phone:'0700123456'});
  const trader=savePerson(s,{name:'شرکت تجارتی برادران احمدی',phone:'0799001122'});
  const second=savePerson(s,{name:'حاجی عبدالرحمان',phone:'0700345678'});
  const driver=savePerson(s,{name:'محمد کریم'});
  const vehicle=saveVehicle(s,{vehicle_number:'12',plate_number:'هرات 12345',chassis_number:'AF-1201',vehicle_type_key:'tanker'});
  const vehicle2=saveVehicle(s,{vehicle_number:'25',plate_number:'هرات 25312',vehicle_type_key:'trailer'});
  const item=(name,quantity,unit_key,total_weight)=>({item_name:name,quantity,unit_key,total_weight});
  for(const [p,v,rows] of [[trader,vehicle,[item('آرد','150','sack','7.5'),item('روغن','40','carton','2')]], [second,vehicle2,[item('برنج','250','sack','12.5')]]]){
    const b=saveWaybill(s,{person_id:p.id,driver_id:driver.id,origin:'اسلام قلعه',destination:'هرات',document_date:date,currency:'AFN',rate_per_ton:'2000'},[item('آرد','100','sack','5')]);
    const entry=saveEntry(s,{person_id:p.id,waybill_id:b.logical_id,vehicle_id:v.id,entry_date:date,description:'بار تجارتی'},rows.map((r,i)=>({...r,iranian_vehicle_plate:'IR-'+(123+i),iranian_vehicle_chassis:'CH-'+(456+i)})));
    if(p.id===trader.id){const key=knownGoods(s,p.id)[0].key; for(const [type,quantity] of [['transfer','60'],['delivery','100']])saveMovement(s,p.id,type,{key,quantity,movement_date:date,description:'انتقال به هرات'});}
  }
  for(const [kind,amount,description] of [['receive','125500','دریافت پول کرایه'],['payment','28000','پرداخت به تاجر'],['income','12000','کرایه حمل'],['expense','3500','مصرف تیل']]){
    saveOperation(s,kind,{person_id:trader.id,category_id:s.select('financial_categories').find(r=>r.type===kind)?.id,amount,currency:'AFN',transaction_date:date,description});
  }
  return {person:trader.id,entry:s.select('shipments').find(r=>r.person_id===trader.id).logical_id};
}'''

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--source',type=Path,default=ROOT.parent)
    parser.add_argument('--out',type=Path,default=ROOT/'screenshots')
    parser.add_argument('--widths',nargs='+',type=int,default=[390,1440])
    parser.add_argument('--locales',nargs='+',choices=['fa-AF','ps-AF'],default=['fa-AF'])
    args=parser.parse_args();args.out.mkdir(parents=True,exist_ok=True)
    if not (args.source/'index.html').exists(): raise SystemExit('Missing actual prototype/index.html')
    html=local_html(args.source);js=bundle(args.source)
    start=js.index('window.__localModules[\"app\"]')
    try:
        with sync_playwright() as p:
            browser=p.chromium.launch(executable_path=shutil.which('chromium') or shutil.which('google-chrome'),headless=True,args=['--no-sandbox'])
            for lang in args.locales:
                for width in args.widths:
                    page=browser.new_page(viewport={'width':width,'height':844 if width<600 else 900},device_scale_factor=1)
                    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
                    page.set_content(html);page.add_script_tag(content=js[:start]);ids=page.evaluate(SEED);page.add_script_tag(content=js[start:]);page.locator('main h1').wait_for();page.locator('#language').select_option(lang)
                    routes=[('home','home'),('persons','persons'),('person',f'persons/{ids["person"]}'),('vehicles','vehicles'),('waybills','waybills'),('shipments','shipments'),('trader',f'shipments/{ids["person"]}'),('entry',f'shipments/{ids["person"]}/entry/{ids["entry"]}')]
                    def go(route):
                        page.evaluate('(r)=>location.hash=r',route);page.locator(f'main[data-route="{route.split("/")[0]}"]').wait_for();page.wait_for_timeout(100)
                    def shot(name,full=True):
                        page.screenshot(path=str(args.out/f'{lang}-{width}-{name}.png'),full_page=full,animations='disabled');print(f'{lang} {width}px {name} overflow={page.evaluate("document.documentElement.scrollWidth > innerWidth")}')
                    for name,route in routes:
                        go(route);shot(name)
                    go('shipments');page.locator('#entry-add').click();page.locator('#entry-trader-trigger').click();page.locator('#entry-trader-options [data-value='+json.dumps(str(ids['person']))+']').click();shot('entry-form',False);page.locator('#modal [data-close]').click()
                    go('home');page.locator('[data-new="receive"]').click();shot('receive-form',False)
                    if errors: raise RuntimeError(errors)
                    page.close()
            browser.close()
    finally: pass
if __name__=='__main__':main()
