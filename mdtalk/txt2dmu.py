## Convert a lecture .txt file to .dmu (dumb markup)
## Usage: python3 txt2dmu.py file.txt > file.dmu
## Meant to be run once per lecture: the .dmu is then edited by hand

## * Joins the lines of each paragraph into one line (keeping the first line's tabs)
## * Leaves comment lines (# ) and slide separators on their own lines
## * Changes simple LaTeX markup to markdown

import re
import sys

sep = re.compile(r"^-{16,}\s*$")
comment = re.compile(r"^#+([ #]|$)")

def inline(text):
	## Quotes
	text = re.sub(r"``(.*?)(''|\")", r'"\1"', text)
	## Font changes, when the argument has no braces
	for cmd, mark in (("emph", "*"), ("textit", "*"), ("textsl", "*"), ("textbf", "**")):
		text = re.sub(r"\\" + cmd + r"\{([^{}]*)\}", lambda m: mark + m.group(1).strip() + mark, text)
	for cmd, mark in (("em", "*"), ("it", "*"), ("sl", "*"), ("bf", "**")):
		text = re.sub(r"\{\\" + cmd + r"\s+([^{}]*)\}", lambda m: mark + m.group(1).strip() + mark, text)
	## Pandoc needs $ next to the math it encloses
	text = re.sub(r"(?<![$\\])\$(?!\$)\s*([^$]+?)\s*\$", r"$\1$", text)
	return text

def paragraph(lines):
	out, text = [], []
	def flush():
		if text:
			out.append(inline(" ".join(text)))
			text.clear()
	for line in lines:
		if comment.match(line) or sep.match(line):
			flush()
			out.append(line)
		elif not text:
			tabs = len(line) - len(line.lstrip("\t"))
			text.append("\t" * tabs + line.strip())
		else:
			text.append(line.strip())
	flush()
	return out

with open(sys.argv[1]) as f:
	body = f.read()

pars = re.split(r"\n[ \t]*\n", body.strip("\n"))
print("\n\n".join("\n".join(paragraph(p.split("\n"))) for p in pars))
