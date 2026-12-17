import json

def choose(page, selector, value=None, index=None, query=None):
    native=page.locator(selector)
    trigger=page.locator(selector+'-trigger')
    if not trigger.count():
        return native.select_option(value=value,index=index)
    if value is None: value=native.locator('option').nth(index).get_attribute('value')
    if trigger.get_attribute('aria-expanded')!='true': trigger.click()
    if query is not None: page.locator(selector+'-options input').fill(query)
    page.locator(selector+'-options [data-value='+json.dumps(str(value))+']').click()
    assert native.input_value()==str(value)
