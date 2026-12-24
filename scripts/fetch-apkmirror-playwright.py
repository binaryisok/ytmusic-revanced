"""Fetch a stock APK from APKMirror using a real browser (Playwright).

APKMirror answers plain HTTP clients with a Cloudflare challenge; a full Chromium
session gets through. The file is downloaded through the browser's own download
stack, so the bytes never depend on our HTTP client.
"""
import os, sys, time
from playwright.sync_api import sync_playwright, TimeoutError as PWTimeout

url = os.environ.get("RELEASE_URL")
want = os.environ.get("WANT_ARCH", "arm64-v8a")
wantdpi = os.environ.get("WANT_DPI", "nodpi")
out = os.environ.get("OUT", "/tmp/base.apk")

with sync_playwright() as p:
    b = p.chromium.launch(headless=True)
    ctx = b.new_context(accept_downloads=True,
        user_agent="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36")
    pg = ctx.new_page()
    pg.goto(url, wait_until="domcontentloaded", timeout=90000)
    for _ in range(20):
        if "Just a moment" not in pg.content():
            break
        time.sleep(2)
    print("title:", pg.title())
    print("challenge:", "Just a moment" in pg.content())

    rows = pg.eval_on_selector_all(
        "div.table-row",
        "els => els.map(e => [e.innerText.replace(/\\s+/g,' ').trim(), (e.querySelector('a')||{}).href || ''])")
    print("rows:", len(rows))
    variant = None
    for text, href in rows:
        if want in text and wantdpi in text:
            variant = href
            print("MATCH:", text[:90], href)
            break
    if not variant:
        for text, href in rows[:15]:
            print("  row:", text[:100], href[:90])
        sys.exit("no matching variant")

    pg.goto(variant, wait_until="domcontentloaded", timeout=90000)
    btn = None
    for _ in range(15):
        btn = pg.query_selector("a[href*='download/?key=']") or pg.query_selector("a.btn[href*='download']")
        if btn:
            break
        time.sleep(1)
    if not btn:
        print(pg.content()[:800])
        sys.exit("download button not found")
    dl_href = btn.get_attribute("href")
    print("button:", dl_href)
    if dl_href.startswith("/"):
        dl_href = "https://www.apkmirror.com" + dl_href

    pg.goto(dl_href, wait_until="domcontentloaded", timeout=90000)
    link = None
    for _ in range(20):
        link = pg.query_selector("a[rel='nofollow']")
        if link:
            break
        time.sleep(1)
    if not link:
        sys.exit("nofollow link not found")
    final = link.get_attribute("href")
    if final.startswith("/"):
        final = "https://www.apkmirror.com" + final
    print("final link:", final)

    with pg.expect_download(timeout=300000) as dl_info:
        pg.goto(final, wait_until="commit", timeout=90000)
    d = dl_info.value
    d.save_as(out)
    print("saved", out, os.path.getsize(out))
    print("FROM_URL:", d.url)
