from playwright.sync_api import sync_playwright
URL="http://127.0.0.1:8000/"
with sync_playwright() as p:
    browser=p.chromium.launch(channel="chrome")
    for width in (360,390,768,1280,1440):
        for lang in ("fa-AF","ps-AF"):
            page=browser.new_page(viewport={"width":width,"height":900})
            errors=[]; external=[]
            page.on("pageerror",lambda e: errors.append(str(e)))
            page.on("console",lambda m: errors.append(m.text) if m.type=="error" else None)
            page.on("request",lambda r: external.append(r.url) if not r.url.startswith((URL,"data:")) else None)
            page.goto(URL);page.locator("#language").select_option(lang)
            def go(r):
                page.evaluate("(r)=>location.hash=r",r)
                page.wait_for_function("r=>location.hash==='#'+r&&document.querySelector('main')?.dataset.route===r.split('/')[0]",arg=r)
            def click(q): page.locator(q).click()
            def fill(q,v): page.locator(q).fill(v)
            def check():
                assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
                if page.locator("#modal").is_visible(): assert page.locator("#modal").evaluate("d=>d.scrollWidth<=d.clientWidth+1")
            def save():
                check();click("#modal [type=submit]");page.locator("#modal").wait_for(state="hidden")
            go("persons")
            for name in ("Trader","Driver"):
                click("#add-person");fill("#p-name",name);save()
            go("vehicles");click("#transport-add");fill("#v-vehicle_number","12");fill("#v-plate_number","X");page.locator("#v-type").select_option("tanker");page.locator("#v-owner").select_option("1");save()
            fill("#transport-search","X");assert page.locator("#transport-list a").count()==1
            click("#transport-list a");page.locator("#vehicle-total").wait_for();click("#transport-edit");fill("#v-brand","Test");save()
            click("#vehicle-expense");page.locator("#op-category").select_option(index=1);fill("#op-amount","5000");save()
            assert "5,000" in page.locator("#vehicle-total").inner_text()
            click("#vehicle-report");assert "5,000" in page.locator("#modal").inner_text();click("#modal [data-close]")
            click("#vehicle-expenses [data-op]");click("#modal [data-edit]");fill("#op-amount","6000");save();assert "6,000" in page.locator("#vehicle-total").inner_text()
            click("#vehicle-expenses [data-op]");click("#modal [data-edit]");fill("#op-amount","5000");save()
            go("expenses");click("[data-new=expense]");page.locator("#op-category").select_option(index=1);fill("#op-amount","3000");save()
            assert "8,000" in page.locator("#list-total").inner_text()
            go("home");assert "-8,000" in page.locator(".amount bdi").inner_text()
            go("waybills");click("#transport-add");fill("#w-number","12");fill("#w-trader-search","Trader");page.locator("#w-trader").select_option("1");fill("#w-driver-search","Driver");page.locator("#w-driver").select_option("2")
            fill("#w-origin","Herat");fill("#w-destination","Kabul");fill("#w-rate","2000")
            def row(i,w):
                fill(f"#name-{i}","Flour");fill(f"#qty-{i}","100");page.locator(f"#unit-{i}").select_option("sack");fill(f"#weight-{i}",w)
            row(1,"5");click("#cargo-add");row(2,"10");assert "30,000" in page.locator("#freight-live").inner_text()
            before=page.evaluate("localStorage.getItem('transit-simple:v1:data')")
            page.evaluate("()=>{window.originalSet=Storage.prototype.setItem;Storage.prototype.setItem=()=>{throw Error('quota')}}")
            click("#modal [type=submit]");assert page.locator("#modal [role=alert]").inner_text();assert page.locator("#modal").is_visible()
            assert page.evaluate("localStorage.getItem('transit-simple:v1:data')")==before
            assert not page.locator("#toast").inner_text()
            page.evaluate("()=>{Storage.prototype.setItem=window.originalSet}")
            page.evaluate("()=>{const f=document.querySelector('#modal form');f.dispatchEvent(new Event('submit',{cancelable:true}));f.dispatchEvent(new Event('submit',{cancelable:true}))}")
            page.locator("#modal").wait_for(state="hidden");assert page.locator("#transport-list a").count()==1
            fill("#transport-search","Flour");assert page.locator("#transport-list a").count()==1
            click("#transport-list a");page.locator("#bill-preview").wait_for();click("#bill-preview");assert "30,000" in page.locator("#modal").inner_text();click("#modal [data-close]")
            click("#transport-edit");page.locator('[data-cargo-row="2"] [data-remove-row]').click();fill("#weight-1","2.5");save();assert "5,000" in page.locator("main .amount").inner_text()
            page.reload();assert "5,000" in page.locator("main .amount").inner_text();click("#transport-delete");click("#modal [data-confirm]");assert page.locator("#transport-list a").count()==0
            go("vehicles/1");page.locator("#vehicle-total").wait_for();click("#transport-delete");click("#modal [data-confirm]");assert page.locator("#transport-list a").count()==0
            go("expenses");assert "8,000" in page.locator("#list-total").inner_text()
            go("home");assert "-8,000" in page.locator(".amount bdi").inner_text();page.locator("#currency").select_option("USD");page.locator("#language").select_option("ps-AF" if lang=="fa-AF" else "fa-AF");page.reload();assert page.locator("#currency").input_value()=="USD";check()
            assert not errors,errors;assert not external,external
            page.close();print(f"PASS: TS-P03 {width}px {lang}",flush=True)
    browser.close()
