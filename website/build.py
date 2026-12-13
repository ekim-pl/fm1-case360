"""Build Case 360 with the shared Pages theme and the FM-1 header."""
import argparse
from pathlib import Path
import subprocess
import sys

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--template", type=Path, default=Path(".ekim-pages"))
parser.add_argument("--out", type=Path, default=Path("docs/site"))
args = parser.parse_args()
subprocess.run([sys.executable, args.template / "scripts/build_site.py", "--out", args.out],
               check=True)

for page in args.out.glob("*.html"):
    html = page.read_text()
    before, header = html.split("<header>")
    header, after = header.split("</header>")
    brand, menu, languages, repo = header.strip().splitlines()
    if not all(token in line for token, line in [
        ("FM-1 Case 360", brand), ("<nav ", menu),
        ("gtranslate_wrapper", languages), ('class="repo"', repo),
    ]):
        raise ValueError(f"Unexpected Pages header in {page}")
    brand = brand.replace("FM-1 Case 360", "<span>FM-1 <span>Case 360</span></span>")
    repo = repo.replace('class="repo"', 'class="repo" aria-label="GitHub" title="GitHub"')
    repo = repo.replace(">GitHub</a>", "></a>")
    before = before.replace("</head>", '  <link rel="stylesheet" href="assets/header.css">\n</head>')
    page.write_text(f"""{before}<header>
    {brand}
    <div class="languages">{languages.strip()}</div>
{repo}
{menu}
  </header>{after}""")
