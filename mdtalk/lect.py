## Translate a lecture .dmu file into pandoc markdown, using a .fmt file
## Usage: python3 lect.py <file.dmu> <file.fmt> (any order)
## Rewrite of talkdir/lect.pl, on the scaffold of usTests/tests/lect.py

## Input is slides separated by !SEP; slides are paragraphs separated by blank lines
## Paragraphs are items (or LaTeX paragraphs); commands work on lines
## * The first word of a line is its command, if the .fmt knows it
## * The first line of a slide, if it has no command, is formatted with DEFHEAD
## * Any other line is formatted with DEFCOMM
## * The formatted lines of a paragraph are joined into one item
##   (commands that make blocks, like headings and columns, need their own paragraph)
## Leading tabs on the first line of a paragraph make list items: depth n → 4(n-1) spaces + "- "
## A slide that doesn't start with a heading starts with !NEWSLIDE, if the .fmt defines it
## A slide with a paragraph that starts with NULLSLIDE is dropped; ENDTALK ends the talk

## Patterns (same meanings as lect.pl, but "the rest" now means the rest of the line):
## %%     the rest of the line (every %% gets the same text)
## %+     the rest of the line, without using it up
## %!     discard the rest of the line (a pattern of just %! drops the line)
## %_     the rest of the line (same as %%, kept for old rules)
## %|     the next sentence (up to . ! ? or |; the | is dropped)
## %?     discard the next word
## %^     the next word, if there is one
## %      the next word
## ^      (at the start of a result) format the result again, as a new line
## \n     newline (write "\n " before a letter, to avoid \newpage-style collisions)
## A % right after a digit is a literal percent (width=54%)

import re
import sys

files = {f.rsplit(".", 1)[-1]: f for f in sys.argv[1:]}
srcfile = files.get("dmu") or files.get("txt")
fmtfile = files["fmt"]

com, spec = {}, {}
with open(fmtfile) as f:
	for line in f:
		parts = line.rstrip("\n").split(None, 1)
		if not parts or parts[0].startswith("#"):
			continue
		pat = parts[1] if len(parts) > 1 else ""
		if parts[0].startswith("!"):
			spec[parts[0][1:]] = pat
		else:
			com[parts[0]] = pat

sep = spec.get("SEP", r"-{16,}")
reserved = ("NULLSLIDE", "ENDTALK")

def warn(msg):
	print(srcfile + ": " + msg, file=sys.stderr)

## Fill a pattern from text, consuming text as the pattern asks
def substitute(pat, text):
	pat = re.sub(r"\\n( |(?![A-Za-z]))", "\n", pat)
	out = []
	rest = None
	for tok in re.split(r"(?<!\d)(%%|%!|%\+|%_|%\||%\?|%\^|%)", pat):
		if tok in ("%%", "%_"):
			if rest is None:
				rest, text = text, ""
			out.append(rest)
		elif tok == "%+":
			out.append(text)
		elif tok == "%!":
			text = ""
		elif tok == "%|":
			m = re.match(r"\s*([^|.!?]*[|.!?]?)\s*", text)
			out.append(m.group(1).rstrip("|").strip())
			text = text[m.end():]
		elif tok in ("%?", "%^"):
			m = re.match(r"\s*(\S*)\s*", text)
			if tok == "%^":
				out.append(m.group(1))
			text = text[m.end():]
		elif tok == "%":
			m = re.match(r"\s*([^\s|]+)\s*", text)
			if not m:
				sys.exit(srcfile + ": % doesn't match \"" + text + "\" in " + pat)
			out.append(m.group(1))
			text = text[m.end():]
		else:
			out.append(tok)
	res = "".join(out)
	if text.strip() and not any(r in res for r in reserved):
		warn("orphan text " + text)
	return res

## Format one line; first says whether it can be a slide title
def line(text, first):
	while True:
		word, rest = (text.split(None, 1) + ["", ""])[:2]
		if word in com:
			pat, arg = com[word], rest
		elif first and "DEFHEAD" in com:
			pat, arg = com["DEFHEAD"], text
		else:
			pat, arg = com.get("DEFCOMM", "%%"), text
		first = False
		text = substitute(pat, arg)
		if not text.startswith("^"):
			return text.strip()
		text = text[1:].strip()

## Return (depth, formatted text) for one paragraph
def paragraph(par, first):
	lines = par.split("\n")
	depth = len(lines[0]) - len(lines[0].lstrip("\t"))
	done = []
	for l in lines:
		l = l.strip()
		if not l:
			continue
		done.append(line(l, first and depth == 0))
		first = False
	return depth, "\n".join(d for d in done if d)

## Put paragraphs together, turning depths into markdown lists
## Items stay separated by blank lines (loose lists), so bulletspace.tex sets the spacing
def assemble(pars):
	out = ""
	level = 0
	for depth, text in pars:
		if not text:
			continue
		if depth == 0:
			level = 0
			out += "\n\n" + text
			continue
		d = min(depth, level + 1)
		indent = "    " * (d - 1)
		item = indent + "- " + text.replace("\n", "\n" + indent + "  ")
		out += "\n\n" + item
		level = d
	return out.strip("\n")

with open(srcfile) as f:
	body = f.read()

## Comment lines (as in lect.pl)
body = re.sub(r"^#+([ #][^\n]*)?\n?", "", body, flags=re.M)

slides = []
for slide in re.split(r"^" + sep + r"[ \t]*$", body, flags=re.M):
	pars = [p.strip("\n") for p in re.split(r"\n[ \t]*\n", slide) if p.strip()]
	done = []
	first = True
	for p in pars:
		done.append(paragraph(p, first))
		first = False
	texts = [t for _, t in done if t]
	if any(t.startswith("ENDTALK") for t in texts):
		break
	if any(t.startswith("NULLSLIDE") for t in texts):
		continue
	md = assemble(done)
	if md:
		## A slide without a heading still needs its own frame
		if "NEWSLIDE" in spec and not md.startswith("#"):
			md = spec["NEWSLIDE"] + "\n\n" + md
		slides.append(md)

print("\n\n".join(slides))
