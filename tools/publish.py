"""実行記録から図版を撮影し、章原稿から書籍 PDF を組む。"""
import argparse
import html
import os
import re
from pathlib import Path

import markdown
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
BOOK = ROOT / "book"
chapters = sorted((ROOT / "course").glob("0*/*.md"))
levels = ["初級編", "中級編", "上級編"]


def capture(page, run):
    for n in range(1, 31):
        page.goto((run / f"ch{n:02}.html").as_uri())
        folder = ROOT / f"course/images/ch{n:02}"
        folder.mkdir(parents=True, exist_ok=True)
        indexes = [1, 3, 4] if n == 1 else [1, 2]
        for i, step in enumerate(indexes, 1):
            selector = f"#step-{step}" + ("" if n == 1 else " article")
            page.locator(selector).screenshot(path=folder / f"{i:02}.png")


def typeset(page):
    pages = []
    titles = []
    folios = []

    def sheet(body, header="", style="", anchor=""):
        pages.append((body, header, style, anchor))

    def md(text):
        return markdown.markdown(text, extensions=["fenced_code"])

    sheet('<span>DELTA LAKE　／　実践入門</span><div class="rule"></div>'
          '<h1>注文帳で学ぶ<br>Delta Lake</h1><p>WSL Ubuntu で始める<br>30 章のハンズオン</p>'
          '<div class="imprint">Apache Spark 4.3.0　・　Delta Lake 4.5.0 RC1</div>', style="cover")
    intro = (ROOT / "README.md").read_text().split("### 本書の使い方")[1].split("### 第1部")[0]
    sheet('<h1>本書の使い方</h1>' + md(intro), "はじめに")
    for level in levels:
        sheet("", "目次", "toc")
    for n, path in enumerate(chapters, 1):
        source = path.read_text()
        title = source.splitlines()[0].split("　", 1)[1]
        titles.append(title)
        folios.append(len(pages) + 1)
        text = re.split(r"^> .*?\n\n", source, maxsplit=1, flags=re.M)[1]
        text = text.rsplit("\n\n", 1)[0]
        text = text.replace("../images/", (ROOT / "course/images").as_uri() + "/")
        if n == 1:
            sections = re.split(r"\n(?=## (?:[2-5]　|Windows 側))", text)
        else:
            sections = re.split(r"\n(?=## (?:2　|自分で確かめる|端末で|編集して))", text)
        header = f"第{(n-1)//10+1}部　{levels[(n-1)//10]}"
        sheet(f'<div class="eyebrow">第 {n} 章</div><h1>{title}</h1>' + md(sections[0]),
              header, anchor=f"ch{n}")
        for section in sections[1:]:
            sheet(md(section), f"第{n}章　{title}")
    for part, level in enumerate(levels):
        body = f'<div class="eyebrow">目次　／　第 {part+1} 部</div><h1>{level}</h1>'
        for idx in range(10 * part, 10 * part + 10):
            body += (f'<a href="#ch{idx+1}"><b>{idx+1:02}</b>'
                     f'<span>{html.escape(titles[idx])}</span><small>{folios[idx]}</small></a>')
        pages[part+2] = (body, "注文帳で学ぶ Delta Lake", "toc", "")
    guide = (BOOK / "guide.md").read_text().replace("../course/images/", (ROOT / "course/images").as_uri() + "/")
    for entry in re.split(r"^## ", guide, flags=re.M)[1:]:
        heading, body = entry.split("\n", 1)
        sheet(f'<div class="eyebrow">付録</div><h1>{heading}</h1>' + md(body), "用語・実習の手引き")
    sheets = []
    for i, (body, header, style, anchor) in enumerate(pages, 1):
        running = f'<div class="running">{header}</div>' if header else ""
        footer = f'<footer><span>注文帳で学ぶ Delta Lake</span><b>{i}</b></footer>' if header else ""
        sheets.append(f'<section class="sheet {style}" id="{anchor or "page"+str(i)}">'
                      f'{running}<main>{body}</main>{footer}</section>')
    proof = ROOT / ".lab/proof.html"
    proof.parent.mkdir(exist_ok=True)
    proof.write_text('<!doctype html><html lang="ja"><meta charset="utf-8"><title>注文帳で学ぶ Delta Lake</title>'
                     + '<style>' + (BOOK / "print.css").read_text() + '</style>' + ''.join(sheets))
    page.goto(proof.as_uri())
    page.evaluate("document.fonts.ready")
    problems = page.locator(".sheet:not(.cover)").evaluate_all("""pages => pages.flatMap((p,i) => {
      const main = p.querySelector('main'), foot = p.querySelector('footer');
      return main.getBoundingClientRect().bottom > foot.getBoundingClientRect().top - 8 ||
        [...p.querySelectorAll('img')].some(im => !im.naturalWidth) ? [i+2] : [];
    })""")
    if problems:
        raise ValueError(f"要確認ページ: {problems}")
    page.pdf(path=BOOK / "learn-delta-ja.pdf", print_background=True, prefer_css_page_size=True,
             outline=True, tagged=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run", type=Path, help="全章の実行記録を含むディレクトリ")
    args = parser.parse_args()
    with sync_playwright() as api:
        browser = api.chromium.launch(executable_path=os.environ.get("BOOK_CHROMIUM"))
        page = browser.new_page(viewport={"width": 900, "height": 1200}, device_scale_factor=3)
        if args.run:
            capture(page, args.run.resolve())
        typeset(page)
        browser.close()
