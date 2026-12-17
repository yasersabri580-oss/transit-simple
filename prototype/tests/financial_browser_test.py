"""TS-P02 actual browser workflows in both languages and all widths."""
from playwright.sync_api import sync_playwright
from picker_test_helper import choose
URL="http://127.0.0.1:8000/"
with sync_playwright() as p:
    browser=p.chromium.launch(channel="chrome")
    for width in (360,390,768,1280,1440):
        for lang in ("fa-AF","ps-AF"):
            page=browser.new_page(viewport={"width":width,"height":900})
            errors=[]; external=[]
            page.on("pageerror",lambda e: (errors.append(str(e)),print("PAGE ERROR:",str(e),flush=True)))
            page.on("console",lambda m: errors.append(m.text) if m.type=="error" else None)
            page.on("request",lambda r: external.append(r.url) if not r.url.startswith((URL,"data:")) else None)
            page.goto(URL);page.locator("#language").select_option(lang)
            def go(route):
                page.evaluate("(r)=>location.hash=r",route)
                page.wait_for_function("r=>location.hash==='#'+r && document.querySelector('main')?.dataset.route===r.split('/')[0]",arg=route)
            def click(selector):
                page.locator(selector).click()
            def save():
                click("#modal [type=submit]")
                page.locator("#modal").wait_for(state="hidden")
            def check():
                assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
                if page.locator("#modal").is_visible():
                    assert page.locator("#modal").evaluate("d=>d.scrollWidth<=d.clientWidth+1")
            def op(kind,amount,person=False,custom=False,date="2026-01-01"):
                click("[data-new="+kind+"]")
                if person and page.locator("#op-person").input_value()=="":
                    choose(page,"#op-person",index=1,query="Test Person")
                if custom:
                    click(".category-options summary")
                    page.locator("#new-category").fill("Custom category")
                    click("#add-category")
                elif kind in ("income","expense"):
                    page.locator("#op-category").select_option(index=1)
                page.locator("#op-amount").fill(str(amount))
                page.locator("#op-description").fill("Test operation")
                page.locator("#op-date").fill(date)
                check();save();check()
            go("persons");click("#add-person");page.locator("#p-name").fill("Test Person");page.locator("#p-phone").fill("0700123456");save()
            page.locator("#filter-search").fill("0700123456");assert page.locator("#finance-list a").count()==1
            click("#finance-list a");page.wait_for_function("location.hash==='#persons/1'");page.locator("#person-balance").wait_for()
            op("payment",10000,True);op("receive",4000,True)
            assert "6,000" in page.locator("#person-balance").inner_text()
            click("#statement");assert "6,000" in page.locator("#modal").inner_text();click("#modal [data-close]")
            go("cashboxes");assert "-6,000" in page.locator("#list-total").inner_text();op("addition",50000)
            go("incomes");op("income",8000,custom=True)
            go("expenses");op("expense",3000)
            go("home");assert "49,000" in page.locator(".amount bdi").inner_text()
            go("receipts");click("#finance-list [data-op]");click("#modal [data-preview]");assert "4,000" in page.locator("#modal").inner_text();click("#modal [data-close]")
            go("payments");click("#finance-list [data-op]");click("#modal [data-edit]");page.locator("#op-amount").fill("12000");save()
            go("persons/1");assert "8,000" in page.locator("#person-balance").inner_text()
            go("receipts");click("#finance-list [data-op]");click("#modal [data-delete]");click("#modal [data-confirm]")
            assert page.locator("#finance-list [data-op]").count()==0
            go("home");assert "43,000" in page.locator(".amount bdi").inner_text()
            page.locator("#currency").select_option("USD");assert page.locator(".amount bdi").inner_text()=="0"
            click("[data-new=receive]");choose(page,"#op-person",index=1);page.locator("#op-amount").fill("0.1");page.locator("#op-description").fill("USD")
            page.evaluate("()=>{const f=document.querySelector('#modal form');f.dispatchEvent(new Event('submit',{cancelable:true}));f.dispatchEvent(new Event('submit',{cancelable:true}));}")
            assert page.locator(".amount bdi").inner_text()=="0.1"
            page.reload();assert page.locator("#currency").input_value()=="USD";assert page.locator(".amount bdi").inner_text()=="0.1"
            page.locator("#currency").select_option("AFN")
            page.locator("#language").select_option("ps-AF" if lang=="fa-AF" else "fa-AF")
            go("persons/1");click(".secondary-actions summary");click("#delete-person");click("#modal [data-confirm]")
            go("home");assert "55,000" in page.locator(".amount bdi").inner_text()
            page.locator("#currency").select_option("USD");assert page.locator(".amount bdi").inner_text()=="0"
            check();assert not errors,errors;assert not external,external
            page.close()
            print(f"PASS: TS-P02 {width}px {lang}",flush=True)
    browser.close()
