"""Real Chromium interactions with actual app modules; memory-backed storage, not HTTP CI."""
from pathlib import Path
import argparse, json, shutil
from playwright.sync_api import sync_playwright
from visual_review import bundle,local_html,SEED
from picker_test_helper import choose
SOURCE=Path(__file__).resolve().parents[1]
html=local_html(SOURCE);js=bundle(SOURCE);start=js.index('window.__localModules["app"]')
parser=argparse.ArgumentParser();parser.add_argument('--widths',nargs='+',type=int,default=[360,390,768,1280,1440]);parser.add_argument('--locales',nargs='+',default=['fa-AF','ps-AF']);parser.add_argument('--out',type=Path,default=Path('/tmp/transit-visual-smoke'));parser.add_argument('--no-screenshots',action='store_true');args=parser.parse_args();OUT=args.out;OUT.mkdir(parents=True,exist_ok=True)
ROUTES=['home','persons','receipts','payments','cashboxes','incomes','expenses','vehicles','waybills','shipments','reports','company']
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=shutil.which('chromium') or shutil.which('google-chrome'),headless=True,args=['--no-sandbox'])
    for width in args.widths:
      for lang in args.locales:
        page=browser.new_page(viewport={'width':width,'height':844 if width<600 else 900});page.set_default_timeout(7000)
        errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
        page.set_content(html);page.add_script_tag(content=js[:start]);ids=page.evaluate(SEED);page.add_script_tag(content=js[start:]);page.locator('#language').select_option(lang)
        def go(route):
            page.evaluate('(r)=>location.hash=r',route)
            page.wait_for_function('r=>document.querySelector("main")?.dataset.route===r.split("/")[0]&&location.hash==="#"+r',arg=route)
            page.wait_for_timeout(30)
        def click(q):page.locator(q).click()
        def fill(q,v):page.locator(q).fill(v)
        def check():
            assert page.evaluate('document.documentElement.scrollWidth<=innerWidth'),(width,lang,page.url,'page overflow')
            if page.locator('#modal').is_visible():assert page.locator('#modal').evaluate('d=>d.scrollWidth<=d.clientWidth+1'),(width,lang,page.url,'modal overflow')
        def shot(name):
            check()
            if not args.no_screenshots:page.screenshot(path=str(OUT/f'{lang}-{width}-{name}.png'),animations='disabled')
        def save():
            check();click('#modal [type=submit]');page.locator('#modal').wait_for(state='hidden')
        for route in ROUTES:go(route);shot(route)
        # Duplicate names must remain distinct by ID, not name or search result index.
        go('persons');click('#add-person');fill('#p-name','شرکت تجارتی برادران احمدی');save()
        go('home');click('[data-new=receive]');click('#op-person-trigger');fill('#person-search','احمدی');assert page.locator('#op-person-options [data-value]:not([data-value=""])').count()==2;shot('picker');page.locator('#person-search').press('Escape');assert page.locator('#op-person-trigger').get_attribute('aria-expanded')=='false';assert page.locator('#op-person-trigger').evaluate('x=>x===document.activeElement');choose(page,'#op-person',str(ids['person']),query='احمدی');fill('#op-amount','500');fill('#op-description','test');save()
        go('receipts');click('#finance-list [data-op] >> nth=0');click('#modal [data-edit]');fill('#op-amount','600');save();assert '600' in page.locator('#finance-list').inner_text()
        go('persons/'+str(ids['person']));page.locator('#person-balance').wait_for();shot('person');click('#statement');shot('statement');click('#modal [data-close]')
        go('vehicles/1');page.locator('#vehicle-total').wait_for();shot('vehicle');click('#vehicle-report');shot('vehicle-report');click('#modal [data-close]')
        go('waybills/1');page.locator('#bill-preview').wait_for();shot('waybill');click('#bill-preview');shot('waybill-preview');click('#modal [data-close]')
        go('shipments/'+str(ids['person']));page.locator('#trader-tab-goods').wait_for();assert page.locator('[data-panel]:visible').count()==1;assert page.locator('[data-goods]').count()==2;shot('trader');
        for tab in ('incoming','waybills','transfers','deliveries'):
            click('#trader-tab-'+tab);assert page.locator('[data-panel]:visible').count()==1;assert page.locator('#trader-tab-'+tab).get_attribute('aria-selected')=='true';shot('trader-'+tab)
        page.locator('#trader-tab-deliveries').press('Home');assert page.locator('#trader-tab-goods').get_attribute('aria-selected')=='true'
        click('[data-goods-delivery="0"]');fill('#move-qty','1000');save();assert '-' in page.locator('[data-goods="0"]').inner_text();assert page.locator('#trader-tab-goods').get_attribute('aria-selected')=='true'
        click('#trader-tab-transfers');click('#transfer-preview');shot('transfer-preview');click('#modal [data-close]')
        go('shipments');click('#entry-add');choose(page,'#entry-trader',str(ids['person']));choose(page,'#entry-bill','1');choose(page,'#entry-vehicle','1');shot('entry-create')
        for i in range(1,4):
            if i>1:click('#entry-add-row')
            fill(f'#iran-plate-{i}',f'IR-{i}');fill(f'#entry-name-{i}','test cargo');fill(f'#entry-qty-{i}','10');choose(page,f'#entry-unit-{i}','sack');fill(f'#entry-weight-{i}','1.5')
        assert page.locator('[data-entry-row]').count()==3;shot('entry-three-rows');assert page.locator('#modal [type=submit]').evaluate('x=>{const r=x.getBoundingClientRect();return r.top>=0&&r.bottom<=innerHeight+1}');save()
        go('shipments/'+str(ids['person'])+'/entry/'+str(ids['entry']));page.locator('#entry-edit').wait_for();shot('entry');click('#entry-edit');fill('#entry-qty-1','200');shot('entry-edit');save();assert '200' in page.locator('main').inner_text();click('#origin-preview');shot('origin-preview');click('#modal [data-close]')
        click('#entry-delete');shot('confirmation');click('#modal [data-cancel]');assert page.locator('#entry-edit').is_visible();assert not errors,errors
        print(f'PASS {width} {lang}: 12 routes, duplicate picker, keyboard, money edit, five tabs, deficit, 3-row save, entry edit, previews, cancel; memory-backed browser',flush=True);page.close()
    browser.close()
