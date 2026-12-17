from playwright.sync_api import sync_playwright
from picker_test_helper import choose
URL="http://127.0.0.1:8000/"
with sync_playwright() as p:
    browser=p.chromium.launch(channel="chrome")
    for width in (360,390,768,1280,1440):
        for lang in ("fa-AF","ps-AF"):
            page=browser.new_page(viewport={"width":width,"height":900})
            errors=[];external=[]
            page.on("pageerror",lambda e:errors.append(str(e)))
            page.on("console",lambda m:errors.append(m.text) if m.type=="error" else None)
            page.on("request",lambda r:external.append(r.url) if not r.url.startswith((URL,"data:")) else None)
            page.goto(URL);page.locator("#language").select_option(lang)
            def go(r):
                page.evaluate("(r)=>location.hash=r",r)
                page.wait_for_function("r=>location.hash==='#'+r&&document.querySelector('main')?.dataset.route===r.split('/')[0]",arg=r)
            def click(q):page.locator(q).click()
            def fill(q,v):page.locator(q).fill(v)
            def select(q,v):choose(page,q,v)
            def check():
                assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
                if page.locator("#modal").is_visible():assert page.locator("#modal").evaluate("d=>d.scrollWidth<=d.clientWidth+1")
            def save():
                check();click("#modal [type=submit]");page.locator("#modal").wait_for(state="hidden")
            go("persons")
            for name in ("Trader","Driver"):
                click("#add-person");fill("#p-name",name);save()
            go("vehicles");click("#transport-add");fill("#v-vehicle_number","12");save()
            go("waybills");click("#transport-add");select("#w-trader","1");select("#w-driver","2");fill("#w-rate","2000");fill("#name-1","Flour");fill("#qty-1","100");select("#unit-1","sack");fill("#weight-1","5");save()
            go("shipments")
            def row(i,name,q,w,u):
                fill(f"#iran-plate-{i}","IR-123");fill(f"#entry-name-{i}",name);fill(f"#entry-qty-{i}",q);fill(f"#entry-weight-{i}",w);select(f"#entry-unit-{i}",u)
            def form(q,extra=False):
                click("#entry-add");select("#entry-trader","1");select("#entry-bill","1");select("#entry-vehicle","1");row(1,"Flour",q,"7.5","sack")
                if extra:click("#entry-add-row");row(2,"Oil","40","2","carton")
            form("100",True)
            raw=page.evaluate("localStorage.getItem('transit-simple:v1:data')")
            page.evaluate("()=>{window.originalSet=Storage.prototype.setItem;Storage.prototype.setItem=()=>{throw Error('quota')}}")
            click("#modal [type=submit]");assert page.locator("#modal [role=alert]").inner_text();assert page.evaluate("localStorage.getItem('transit-simple:v1:data')")==raw
            page.evaluate("()=>{Storage.prototype.setItem=window.originalSet}")
            page.evaluate("()=>{const f=document.querySelector('#modal form');f.dispatchEvent(new Event('submit',{cancelable:true}));f.dispatchEvent(new Event('submit',{cancelable:true}))}")
            page.locator("#modal").wait_for(state="hidden")
            form("0");save();assert page.locator("#trader-list a").count()==1
            fill("#entry-search","IR-123");assert page.locator("#trader-list a").count()==1
            click("#trader-list a");page.locator("[data-goods]").first.wait_for()
            def move(typ,q):
                click(f"[data-goods-{typ}='0']");fill("#move-qty",q);save()
            move("transfer","60");move("delivery","60");assert "40" in page.locator("[data-goods='0']").inner_text()
            move("delivery","50");assert "-10" in page.locator("[data-goods='0']").inner_text()
            click("#trader-tab-transfers");click("#transfer-preview");assert "60" in page.locator("#modal").inner_text();click("#modal [data-close]")
            go("shipments/1/entry/1");page.locator("#origin-preview").wait_for();click("#origin-preview");assert "9.5" in page.locator("#modal").inner_text();assert "Oil" in page.locator("#modal").inner_text();click("#modal [data-close]")
            click("#entry-edit");fill("#entry-qty-1","120");save()
            click("#entry-expense");page.locator("#op-category").select_option(index=1);fill("#op-amount","5000");save();assert "5,000" in page.locator("#entry-total").inner_text()
            go("vehicles/1");page.locator("#vehicle-total").wait_for();assert page.locator("#vehicle-total bdi").inner_text()=="0"
            go("expenses");assert "5,000" in page.locator("#list-total").inner_text()
            go("home");assert "-5,000" in page.locator(".amount bdi").inner_text()
            go("waybills/1");page.locator("#transport-edit").wait_for();click("#transport-edit");fill("#weight-1","2.5");save()
            go("shipments/1/entry/1");page.locator("#entry-total").wait_for();page.reload();assert "5,000" in page.locator("#entry-total").inner_text()
            click("#entry-delete");click("#modal [data-confirm]");assert "-110" in page.locator("main").inner_text()
            go("home");assert page.locator(".amount bdi").inner_text()=="0"
            select("#currency","USD");select("#language","ps-AF" if lang=="fa-AF" else "fa-AF");page.reload();assert page.locator("#currency").input_value()=="USD"
            check();assert not errors,errors;assert not external,external
            page.close();print(f"PASS: TS-P04 {width}px {lang}",flush=True)
    browser.close()
