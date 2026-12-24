"""Fetch a stock APK from APKMirror with a real browser.

APKMirror answers plain HTTP clients with a Cloudflare challenge. A Chromium
session usually clears it, but not always, so this retries with a fresh browser
context. The bytes come through the browser's own download stack; nothing here
depends on our HTTP client, and no signed URL is written anywhere.

usage: RELEASE_URL=... WANT_ARCH=arm64-v8a WANT_DPI=nodpi OUT=file.apk \
       python3 fetch-apkmirror-playwright.py
"""
import os, sys, time
from playwright.sync_api import sync_playwright

url = os.environ["RELEASE_URL"]
want = os.environ.get("WANT_ARCH", "arm64-v8a")
wantdpi = os.environ.get("WANT_DPI", "nodpi")
out = os.environ.get("OUT", "/tmp/base.apk")
attempts = int(os.environ.get("ATTEMPTS", "4"))
UA = ("Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) "
      "Chrome/131.0.0.0 Safari/537.36")

PROFILE = os.environ.get("PROFILE_DIR", "/tmp/pw-profile")

def one_try(n):
    with sync_playwright() as p:
        headed = os.environ.get("HEADED") == "1"
        args = ["--disable-blink-features=AutomationControlled", "--no-sandbox"]
        if headed:
            # a persistent profile keeps the Cloudflare clearance cookie across attempts
            ctx = p.chromium.launch_persistent_context(PROFILE, headless=False, args=args,
                    accept_downloads=True, user_agent=UA, locale="en-US",
                    viewport={"width": 1366, "height": 900})
            pg = ctx.pages[0] if ctx.pages else ctx.new_page()
        else:
            b = p.chromium.launch(headless=True, args=args)
            ctx = b.new_context(accept_downloads=True, user_agent=UA, locale="en-US")
            pg = ctx.new_page()
        pg.goto(url, wait_until="domcontentloaded", timeout=90000)
        for _ in range(45):
            if "Just a moment" not in pg.content():
                break
            time.sleep(2)
        if "Just a moment" in pg.content():
            print(f"attempt {n}: still behind the Cloudflare challenge")
            return None
        print(f"attempt {n}: title:", pg.title())

        rows = pg.eval_on_selector_all(
            "div.table-row",
            "els => els.map(e => [e.innerText.replace(/\\s+/g,' ').trim(), (e.querySelector('a')||{}).href || ''])")
        variant = next((h for t, h in rows if want in t and wantdpi in t), None)
        if not variant:
            print(f"attempt {n}: no variant matching {want}/{wantdpi}; rows seen: {len(rows)}")
            return None
        print("variant:", variant)

        pg.goto(variant, wait_until="load", timeout=120000)
        try:
            pg.wait_for_load_state("networkidle", timeout=30000)
        except Exception:
            pass
        # the download button sits far down the page and can render lazily
        for _ in range(12):
            pg.mouse.wheel(0, 1200)
            time.sleep(0.4)
        btn = None
        for _ in range(60):
            btn = (pg.query_selector("a[href*='download/?key=']")
                   or pg.query_selector("a.btn[href*='download']")
                   or pg.query_selector("a.downloadButton")
                   or pg.query_selector("a[href*='/download/']"))
            if btn:
                break
            time.sleep(1)
        if not btn:
            anchors = pg.eval_on_selector_all("a", "els => els.map(e => e.getAttribute('href')||'').filter(h => h.includes('download')).slice(0,10)")
            print(f"attempt {n}: download button not found; download-ish hrefs: {anchors}")
            return None
        href = btn.get_attribute("href")
        if href.startswith("/"):
            href = "https://www.apkmirror.com" + href

        pg.goto(href, wait_until="domcontentloaded", timeout=90000)
        link = None
        for _ in range(25):
            link = pg.query_selector("a[rel='nofollow']")
            if link:
                break
            time.sleep(1)
        if not link:
            print(f"attempt {n}: nofollow link not found")
            return None
        final = link.get_attribute("href")
        if final.startswith("/"):
            final = "https://www.apkmirror.com" + final

        download = None
        try:
            with pg.expect_download(timeout=300000) as dl_info:
                try:
                    pg.goto(final, wait_until="commit", timeout=90000)
                except Exception as e:
                    # navigating straight to the file starts a download; Playwright
                    # reports that as an error on goto, which is expected here
                    print(f"attempt {n}: navigation started a download ({type(e).__name__})")
            download = dl_info.value
        except Exception as e:
            print(f"attempt {n}: no download captured: {type(e).__name__}: {e}")
        if download is None:
            return None
        download.save_as(out)
        print("saved", out, os.path.getsize(out))
        return out

for n in range(1, attempts + 1):
    try:
        if one_try(n):
            sys.exit(0)
    except Exception as e:
        print(f"attempt {n} error: {type(e).__name__}: {e}")
    time.sleep(5)
sys.exit("all attempts failed")
