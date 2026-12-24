import os, sys, glob, subprocess
from playwright.sync_api import sync_playwright
url = os.environ.get("RELEASE_URL")
want = os.environ.get("WANT_ARCH", "arm64-v8a")
wantdpi = os.environ.get("WANT_DPI", "nodpi")
out = os.environ.get("OUT", "/tmp/base.apk")
with sync_playwright() as p:
    b = p.chromium.launch(headless=True)
    ctx = b.new_context(accept_downloads=True, user_agent="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36")
    pg = ctx.new_page()
    pg.goto(url, wait_until="domcontentloaded", timeout=90000)
    print("title:", pg.title())
    print("challenge:", "Just a moment" in pg.content())
    rows = pg.eval_on_selector_all("div.table-row", "els => els.map(e => [e.innerText.replace(/\\s+/g,' ').trim(), (e.querySelector('a')||{}).href || ''])")
    print("rows:", len(rows))
    target = None
    for text, href in rows:
        if want in text and wantdpi in text:
            target = href; print("MATCH:", text[:90], href); break
    if not target:
        for text, href in rows[:20]:
            print("  row:", text[:100], href[:80])
    if target:
        pg.goto(target, wait_until="domcontentloaded", timeout=90000)
        btn = pg.query_selector("a.btn[href*='download']")
        print("button:", btn.get_attribute("href") if btn else None)
        with pg.expect_download(timeout=240000) as dl_info:
            btn.click()
            try:
                link = pg.wait_for_selector("a[rel='nofollow']", timeout=60000)
                if link:
                    link.click()
            except Exception as e:
                print("nofollow:", e)
        d = dl_info.value
        d.save_as(out)
        print("saved", out, os.path.getsize(out))
        print("FROM_URL:", d.url)
