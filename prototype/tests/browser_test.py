"""Browser acceptance tests; run against a local static server."""
import base64
from playwright.sync_api import sync_playwright

URL = "http://127.0.0.1:8000/"
ROUTES = ["home", "persons", "receipts", "payments", "cashboxes", "incomes", "expenses", "vehicles", "waybills", "shipments", "reports", "company"]
PNG = base64.b64decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jR3sAAAAASUVORK5CYII=")
with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page()
    errors, external = [], []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
    page.on("request", lambda r: external.append(r.url) if not r.url.startswith(("http://127.0.0.1:8000/", "data:")) else None)
    page.goto(URL)
    page.locator("main h1").wait_for()
    for width in (360, 390, 768, 1280, 1440):
        page.set_viewport_size({"width": width, "height": 900})
        for lang in ("fa-AF", "ps-AF"):
            page.locator("#language").select_option(lang)
            assert page.locator("html").get_attribute("lang") == lang
            assert page.locator("html").get_attribute("dir") == "rtl"
            for route in ROUTES:
                page.evaluate("(route) => location.hash = route", route)
                page.wait_for_function("r => location.hash === '#' + r && document.querySelector('main h1') && document.title.endsWith(document.querySelector('main h1').textContent)", route)
                assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), (width, lang, route)
                if route not in ("home", "company"):
                    assert page.locator("main .empty").count() == 1
            page.reload()
            assert page.locator("html").get_attribute("lang") == lang
    page.set_viewport_size({"width": 360, "height": 800})
    page.locator("#more").click()
    page.locator("#modal a[href='#home']").count()
    page.locator("#modal a[href='#vehicles']").click()
    assert page.locator("main .empty").count() == 1
    page.locator(".mobile-nav a[href='#home']").click()
    page.locator("#currency").select_option("USD")
    page.reload()
    assert page.locator("#currency").input_value() == "USD"
    assert page.locator(".amount bdi").text_content() == "0"
    page.locator("#more").click()
    page.locator("#modal a[href='#company']").click()
    page.locator("#name").fill("شرکت آزمایشی")
    page.locator("#owner_name").fill("مالک نمونه")
    page.locator("#phone").fill("0700000000")
    page.locator("#logo-file").set_input_files({"name":"logo.png","mimeType":"image/png","buffer":PNG})
    page.locator("#logo-preview img").wait_for()
    page.locator("button[type=submit]").click()
    assert page.locator("#toast").text_content()
    page.reload()
    assert page.locator("#name").input_value() == "شرکت آزمایشی"
    assert page.locator("#owner_name").input_value() == "مالک نمونه"
    assert page.locator("#phone").input_value() == "0700000000"
    assert page.locator("#logo-preview img").evaluate("(i) => i.complete && i.naturalWidth > 0")
    assert page.locator(".top .identity strong").text_content() == "شرکت آزمایشی"
    page.locator("#remove-logo").click()
    page.locator("#modal [data-confirm]").click()
    page.locator("button[type=submit]").click()
    page.reload()
    assert page.locator("#logo-preview img").count() == 0
    page.locator("#language").select_option("fa-AF")
    page.locator("#name").fill("نام ذخیره نشود")
    page.evaluate("Storage.prototype.setItem = () => {throw new Error('quota')}")
    page.locator("button[type=submit]").click()
    assert page.locator("#form-error").text_content()
    page.reload()
    assert page.locator("#name").input_value() == "شرکت آزمایشی"
    page.evaluate("localStorage.setItem('transit-simple:v1:data','invalid')")
    page.reload()
    assert page.locator("main [role=alert]").count() >= 1
    page.locator("#name").fill("نام دیگر")
    page.locator("button[type=submit]").click()
    assert page.evaluate("localStorage.getItem('transit-simple:v1:data')") == "invalid"
    assert not external, external
    assert not errors, errors
    print("PASS: 12 routes × 5 widths × 2 locales; refresh, logo, company, currency, storage failures, console and external requests")
    browser.close()
