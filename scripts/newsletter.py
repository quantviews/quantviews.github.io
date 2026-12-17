"""Export a rendered public issue as HTML for Unisender. Does not send email."""
import argparse
from html import escape
from pathlib import Path
from urllib.parse import urljoin

from bs4 import BeautifulSoup

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("issue", help="Issue slug, e.g. 001-vietnam")
parser.add_argument("output", type=Path)
args = parser.parse_args()
if Path(args.issue).name != args.issue:
    parser.error("Expected an issue slug")
path = Path("notes/newsletter") / (args.issue + ".html")
url = urljoin("https://quantviews.github.io/", path.as_posix())
doc = BeautifulSoup((root / "_site" / path).read_text(encoding="utf-8"), "html.parser")
main = doc.select_one("main")
title = escape(main.select_one("h1.title").get_text(strip=True))
subtitle = escape(main.select_one(".subtitle").get_text(strip=True))
main.select_one("header").decompose()
for tag in main.select("script, style, noscript, nav, .anchorjs-link"):
    tag.decompose()
for tag in main.find_all(True):
    if tag.name in ("section", "span", "div"):
        tag.unwrap()
    elif tag.name == "a":
        href = urljoin(url, tag["href"])
        if not href.startswith("https://"):
            raise ValueError(href)
        tag.attrs = {"href": href, "style": "color:#006c69"}
    elif tag.name == "img":
        src = urljoin(url, tag["src"])
        if not src.startswith("https://") or not src.endswith((".png", ".jpg", ".jpeg")):
            raise ValueError("Use a public PNG or JPEG")
        tag.attrs = {"src": src, "alt": tag["alt"], "width": "560",
                     "style": "display:block;width:100%;max-width:560px;height:auto"}
    elif tag.name in ("p", "h2", "h3", "strong", "em", "ul", "ol", "li", "br"):
        tag.attrs = {}
    else:
        raise ValueError(f"Unsupported email element: {tag.name}")
body = main.decode_contents()
html = f"""<!doctype html>
<html lang="ru"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title></head>
<body style="margin:0;background:#ffffff;color:#222c32">
<div style="max-width:560px;padding:24px 20px;margin:auto;font:17px/1.55 Arial,sans-serif">
<a style="color:#006c69" href="{url}">Читать на сайте</a>
<p style="color:#505e67">{subtitle} · Марсель Салихов</p>
<h1 style="font-size:29px;line-height:1.15">{title}</h1>
{body}
<p style="font-size:14px;color:#505e67">Вы подписались на quantviews.
<a style="color:#006c69" href="{{{{UnsubscribeUrl}}}}">Отписаться</a></p>
</div></body></html>"""
args.output.write_text(html, encoding="utf-8")
