from playwright.sync_api import sync_playwright
URL="http://127.0.0.1:8000/"
SEED="""async () => {
 const {createStore}=await import('/js/store.mjs');
 const {savePerson,saveOperation}=await import('/js/finance.mjs');
 const {saveVehicle,saveWaybill}=await import('/js/transport.mjs');
 const {saveEntry,saveMovement,knownGoods}=await import('/js/cargo.mjs');
 const s=createStore(localStorage),p=savePerson(s,{name:'Report Trader'}),d=savePerson(s,{name:'Driver'}),v=saveVehicle(s,{vehicle_number:'12'});
 s.saveCompany({name:'Report Company',logo_path:'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jR3sAAAAASUVORK5CYII='});
 const item={item_name:'Flour',unit_key:'sack',quantity:'100',total_weight:'5',iranian_vehicle_plate:'IR-123'};
 const b=saveWaybill(s,{person_id:p.id,driver_id:d.id,document_date:'2026-01-01',currency:'AFN',rate_per_ton:'2000'},[item]);
 const e=saveEntry(s,{person_id:p.id,vehicle_id:v.id,waybill_id:b.logical_id,entry_date:'2026-01-02'},[item]);
 const op=(kind,amount,date,refs={})=>saveOperation(s,kind,{person_id:p.id,category_id:s.select('financial_categories').find(r=>r.type===kind)?.id,amount,currency:'AFN',description:'Report test',transaction_date:date},null,refs);
 op('payment','10000','2026-01-01');op('receive','4000','2026-01-02');op('expense','5000','2026-01-02',{vehicle_id:v.id});op('expense','3000','2026-01-02');op('expense','2000','2026-01-02',{shipment_id:e.logical_id});
 for(const [type,quantity] of [['transfer','60'],['delivery','110']])saveMovement(s,p.id,type,{key:knownGoods(s,p.id)[0].key,quantity,movement_date:'2026-01-03'});
}"""
with sync_playwright() as p:
 browser=p.chromium.launch(channel="chrome")
 for width in (360,390,768,1280,1440):
  for lang in ("fa-AF","ps-AF"):
   page=browser.new_page(viewport={"width":width,"height":900})
   errors=[];external=[]
   page.on("pageerror",lambda e:errors.append(str(e)))
   page.on("console",lambda m:errors.append(m.text) if m.type=="error" else None)
   page.on("request",lambda r:external.append(r.url) if not r.url.startswith((URL,"data:")) else None)
   page.goto(URL);page.locator("main h1").wait_for();page.evaluate(SEED);page.reload()
   page.locator("#language").select_option(lang)
   page.evaluate("location.hash='reports'");page.locator("#report-type").wait_for()
   def select(q,v):page.locator(q).select_option(v)
   def fill(q,v):page.locator(q).fill(v)
   def click(q):page.locator(q).click()
   def check():
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth"),(width,lang)
    if page.locator("#modal").is_visible():assert page.locator("#modal").evaluate("d=>d.scrollWidth<=d.clientWidth+1")
   def text():return page.locator("#report-result").inner_text()
   def preview():
    click("#report-preview");assert page.locator("#modal img").count()==1;assert "Report Company" in page.locator("#modal").inner_text();check();page.keyboard.press("Escape");page.locator("#modal").wait_for(state="hidden")
   assert "-16,000" in text();preview()
   select("#report-type","statement");select("#report-person","1");fill("#report-from","2026-01-02");assert "10,000" in text() and "6,000" in text();preview()
   click("#report-clear");select("#report-type","expense");assert "10,000" in text()
   select("#report-scope","vehicle");select("#report-ref","1");assert "5,000" in text() and "3,000" not in text()
   select("#report-scope","entry");assert "2,000" in text()
   select("#report-scope","general");assert "3,000" in text();preview()
   select("#report-type","goods");assert "-10" in text();fill("#report-to","2026-01-02");assert "-10" not in text();preview();click("#report-clear")
   select("#report-type","transfers");assert "60" in text();preview()
   click("[data-movement-edit]");fill("#move-qty","40");click("#modal [type=submit]");page.locator("#modal").wait_for(state="hidden");assert "40" in text()
   click("[data-movement-delete]");click("#modal [data-confirm]");assert page.locator("[data-movement-edit]").count()==0
   select("#report-type","deliveries");assert "110" in text();preview()
   select("#report-type","originReport");fill("#report-from","2026-01-03");assert page.locator("[data-report-document]").count()==0;click("#report-clear");fill("#report-search","IR-123");click("[data-report-document]");assert "Flour" in page.locator("#modal").inner_text();assert page.locator("#modal img").count()==1;page.keyboard.press("Escape")
   click("#report-clear");select("#report-type","waybills");click("[data-report-document]");assert "10,000" in page.locator("#modal").inner_text();assert page.locator("#modal img").count()==1;page.keyboard.press("Escape")
   select("#currency","USD");assert page.locator("[data-report-document]").count()==0;page.reload();assert page.locator("#currency").input_value()=="USD"
   check();assert not errors,errors;assert not external,external
   page.close();print(f"PASS: TS-P05 {width}px {lang}",flush=True)
 browser.close()
