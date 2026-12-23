## Lectures through markdown: .dmu → .md (lect.py) → .tex (pandoc) → .pdf (texj)
## linear.draft.pdf: linear.dmu mdtalk/lect.py mdtalk/dmu.format local.dmu.format
## Replaces makestuff/newtalk.mk (the perl .txt pipeline); still uses its talkdir for fmt.pl and the LaTeX pieces

mdtalk ?= mdtalk

ifndef talkdir
-include makestuff/newtalk.def
endif

## talkdir is a link to makestuff/newtalk (templates use talkdir/colors.tex and so on)
Ignore += talkdir
.PRECIOUS: talkdir/%
talkdir/%:
	$(MAKE) talkdir
talkdir:
	/bin/ln -fs $(talkdir) $@

## .dmu files are made once from .txt and then edited by hand
## The rule has no dependencies, so it never overwrites a .dmu; delete one to remake it
## Writes through a temporary file, so a missing .txt doesn't leave an empty .dmu
## newlecture.dmu:
%.dmu:
	python3 $(mdtalk)/txt2dmu.py $*.txt > $@.new && mv $@.new $@

## Formats: dmu.format with output-specific lines, sorted out by fmt.pl (as for the old txt.format)
Ignore += *.dmu.fmt dmu.format
.PRECIOUS: %.dmu.fmt
%.dmu.fmt: dmu.format $(talkdir)/fmt.pl
	$(PUSHSTAR)

dmu.format: $(mdtalk)/dmu.format local.dmu.format
	$(catro)

local.dmu.format:
	touch $@

beamer_outputs = draft final slides
article_outputs = handouts complete outline

## Everything made for an output (.md, .tex, .pdf, …)
Ignore += *.draft.* *.final.* *.slides.*
Ignore += *.handouts.* *.complete.* *.outline.*

define md_rules
.PRECIOUS: %.$(1).md
%.$(1).md: %.dmu $(1).dmu.fmt $(mdtalk)/lect.py
	python3 $(mdtalk)/lect.py $$< $(1).dmu.fmt > $$@
endef
$(foreach o,$(beamer_outputs) $(article_outputs),$(eval $(call md_rules,$(o))))

## Old final revealed items one at a time (see spans.lua)
pandoc_final = -M incremental=true

define beamer_rules
.PRECIOUS: %.$(1).tex
%.$(1).tex: %.$(1).md $(mdtalk)/beamer.pandoc $(mdtalk)/spans.lua
	pandoc $$< -f markdown-auto_identifiers -t beamer --slide-level=3 --template=$(mdtalk)/beamer.pandoc --lua-filter=$(mdtalk)/spans.lua $$(pandoc_$(1)) -o $$@
endef
$(foreach o,$(beamer_outputs),$(eval $(call beamer_rules,$(o))))

define article_rules
.PRECIOUS: %.$(1).tex
%.$(1).tex: %.$(1).md $(mdtalk)/notes.pandoc $(mdtalk)/spans.lua
	pandoc $$< -f markdown-auto_identifiers -t latex --template=$(mdtalk)/notes.pandoc --lua-filter=$(mdtalk)/spans.lua -o $$@
endef
$(foreach o,$(article_outputs),$(eval $(call article_rules,$(o))))
