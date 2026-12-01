import sys

import requests
from bs4 import BeautifulSoup

URL = "https://projects.ensembl.org/darwin-tree-of-life/"

html = requests.get(URL, timeout=60).text
soup = BeautifulSoup(html, "html.parser")

links = []
for a in soup.select('a[href]'):
    href = a["href"]
    if href.endswith(".repeatmodeler.fa"):
        links.append(href)

links = sorted(set(links))
print("\n".join(links))
# The count goes to stderr: stdout is the URL list that the submit scripts
# read line by line, and a footer there was once submitted as a "URL"
# (it created data/N=559/).
print(f"N={len(links)}", file=sys.stderr)

