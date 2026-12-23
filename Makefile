## This is 3SS/Lectures

current: target
-include target.mk

## https://avenue.cllmcmaster.ca/d2l/home/757445
## https://avenue.cllmcmaster.ca/d2l/home/595825

######################################################################

## Getting started

## Request
####  http://avenue.mcmaster.ca/course/course_request_check.php
## Activate (cryptic):
#### Course admin/course offering information/active (then save)

## UPDATE this number EVERYWHERE!
## Then put back one of the old ones maybe
## https://avenue.cllmcmaster.ca/d2l/home/757445
## :%s/757445/757445/g

######################################################################

-include allsteps.mk

-include makestuff/newtalk.def
-include makestuff/perl.def

######################################################################

vim_session:
	bash -ic "vmt notes.md lectures.txt index.md"

## README is for people who might want to actually fork this; may not be up to date
Sources = Makefile
Sources += README.md claude.md germ.md index.md notes.md resources.md

## Keeping track of schedule
Sources += lectures.txt

## Markdown pipeline (see mdtalk/mdtalk.mk): .dmu → .md → .tex → .pdf
## The .txt lectures were converted once with mdtalk/txt2dmu.py (2026 Dec)
Sources += $(wildcard mdtalk/*.py mdtalk/*.format mdtalk/*.lua mdtalk/*.pandoc mdtalk/*.mk)
Sources += local.dmu.format
-include mdtalk/mdtalk.mk

######################################################################

## Kind of a mish-mash, and could maybe be merged
## Resource documents (starting with course evaluations from 2021)

Ignore += swamp.jpg
swamp.jpg: resources/swamp_orig.jpg Makefile
	convert -crop 5760x2304+0+1000 -scale 41.67% $< $@
	## convert -crop 5760x2304 -scale 41.67% $< $@

## Random subject resources
mirrors += drop

## Admin style stuff
## Evals are here, and classroom info should be here
## Pictures are mostly in ../web/
mirrors += resources

######################################################################

# mdirs += boxes life_tables sims

pardirs += exponential ts web
pardirs += compensation bd_models WA_Ebola_Outbreak dd
pardirs += Life_tables structure life_history age competition
pardirs += exploitation sims boxes
pardirs += covidCA

pushdir = web/materials/

hotdirs += $(pardirs)

## Revisit!! 2026 Sep 08 (Tue)
## alldirs += $(pardirs)

######################################################################

## Lectures

## Lectures are .dmu files (see mdtalk/mdtalk.mk); outputs are <lecture>.<format>.pdf
Sources += $(filter-out %.cut.dmu, $(wildcard *.dmu)) $(wildcard *.poll)

# Unit 1 (Intro)

## intro.poll.csv: intro.dmu pollcsv.pl
## intro.html: intro.step
## intro.outline.pdf: intro.dmu

## intro.draft.pdf: intro.dmu
## intro.final.pdf: intro.dmu
## intro.handouts.pdf: intro.dmu
## intro.complete.pdf: intro.dmu
## intro.handouts.docx: intro.handouts.tex

## math.handouts.pdf: math.dmu
## math.complete.pdf: math.dmu

# Unit 2 (Linear population growth)
linear.poll.csv: linear.dmu pollcsv.pl
linear.html: linear.step
linear.outline.pdf: linear.dmu

linear.final.pdf: linear.dmu
linear.draft.pdf: linear.dmu
linear.handouts.pdf: linear.dmu
linear.complete.pdf: linear.dmu

## This pathway exists but has issues; only try if somebody makes a specific request
linear.handouts.docx: linear.handouts.tex

# Unit 3 (Non-linear population growth)

# nonlinear.final.pdf: nonlinear.dmu
# nonlinear.draft.pdf: nonlinear.dmu
# nonlinear.handouts.pdf: nonlinear.dmu
# nonlinear.complete.pdf: nonlinear.dmu

# nonlinear.poll.csv: nonlinear.dmu pollcsv.pl
# nonlinear.html: nonlinear.step
# nonlinear.outline.pdf: nonlinear.dmu

## delay.dmu a suppressed section of nonlinear (2021)

# Unit 4 (Structured populations)

## structure.final.pdf: structure.dmu
## structure.draft.pdf: structure.dmu
## structure.handouts.pdf: structure.dmu
## structure.complete.pdf: structure.dmu

## structure.poll.csv: structure.dmu pollcsv.pl
## structure.html: structure.step
## structure.outline.pdf: structure.dmu

## life_history.final.pdf: life_history.dmu
## life_history.draft.pdf: life_history.dmu
## life_history.handouts.pdf: life_history.dmu
## life_history.complete.pdf: life_history.dmu
## life_history.cut.complete.pdf: life_history.dmu

# Unit 6 (competition)

competition.final.pdf: competition.dmu
competition.draft.pdf: competition.dmu
competition.handouts.pdf: competition.dmu
competition.complete.pdf: competition.dmu

competition.poll.csv: competition.dmu pollcsv.pl
competition.html: competition.step
competition.outline.pdf: competition.dmu

## April Fools!
humble.draft.pdf: humble.dmu
humble.html: humble.step

# Unit 7 (predation)
## exploitation.draft.pdf: exploitation.dmu
## exploitation.final.pdf: exploitation.dmu
## exploitation.handouts.pdf: exploitation.dmu
## exploitation.complete.pdf: exploitation.dmu
## exploitation.poll.csv: exploitation.dmu pollcsv.pl
## exploitation.html: exploitation.step
## exploitation.outline.pdf: exploitation.dmu
## exploitation.cut.complete.pdf: exploitation.dmu

# disease.final.pdf: disease.dmu
# disease.draft.pdf: disease.dmu
# disease.handouts.pdf: disease.dmu
# disease.complete.pdf: disease.dmu

# disease.poll.csv: disease.dmu pollcsv.pl
# disease.html: disease.step
# disease.outline.pdf: disease.dmu

# Unit 8B (Corona supplement)
# Special lesson 2020 (early!) All deleted
# Supplement 2022 put in its place
## 2024: Lifting pathogen aggressiveness; probably pretty deprecated now
## corona.poll.csv: corona.dmu pollcsv.pl
## corona.html: corona.step
## corona.outline.pdf: corona.dmu

## corona.final.pdf: corona.dmu
## corona.draft.pdf: corona.dmu
## corona.handouts.pdf: corona.dmu
## corona.complete.pdf: corona.dmu

## Unit 9 Mutualism and co-operation 
## helping.final.pdf: helping.dmu
## helping.draft.pdf: helping.dmu
## helping.handouts.pdf: helping.dmu
## helping.complete.pdf: helping.dmu

## helping.html: helping.step
## helping.outline.pdf: helping.dmu

######################################################################

## More confusion here; overlap with talks and workshops 2026 Aug 30 (Sun)
Ignore += beamer.tmp

######################################################################

## webpix/dd

Ignore += Heliconius_mimicry.cropped.png
Heliconius_mimicry.cropped.png: webpix/Heliconius_mimicry.png Makefile
	convert -crop 2100x1035+0+1072 $< $@

######################################################################

pandoc_r = pandoc -o $@ $<

%.handouts.docx: %.handouts.tex
	$(pandoc_r)

######################################################################

## Midterm complete notes

## Remember not to allow to CUTOFF magic words in same file
## structure.cut.complete.pdf: structure.dmu
## life_history.cut.complete.pdf: life_history.dmu
## competition.cut.complete.pdf: competition.dmu
## These are intermediate, and are not committed
Ignore += *.cut.dmu
%.cut.dmu: %.dmu
	perl -npe "last if /CUTOFF/" $< | perl -npe "s/UNIT.*/UNIT Provisional notes/" > $@

######################################################################

## Image directories

imageDrop = ~/Dropbox/3SS
## echo "imageDrop = ~/Dropbox/courses/3SS" > local.mk ##
Ignore += local.mk
-include local.mk

testsetup:
	cp ../local.mk .

######################################################################

## Pixfiles (too many!!)
aging.html: aging.step
competition.html: competition.step
dandelions.html: dandelions.step
diseases.html: diseases.step
dynamics.html: dynamics.step
ebola.html: ebola.step
evaluation.html: evaluation.step
exploitation.html: exploitation.step
flu.html: flu.step
health.html: health.step
het.html: het.step
hiv.html: hiv.step
import.html: import.step
journals.html: journals.step
life_history.html: life_history.step
logs.html: logs.step
models.html: models.step
nonlinear.html: nonlinear.step
philosophy.html: philosophy.step
populations.html: populations.step
rabies.html: rabies.step
structure.html: structure.step
units.html: units.step

######################################################################

## Formatting
## Script is mdtalk/lect.py (.dmu → .md); pandoc and spans.lua make the .tex
## Current rules are in mdtalk/dmu.format _and_ local.dmu.format (see the Markdown pipeline section above)
## local.txt.format is the old (perl) version, kept for reference
Sources += local.txt.format

## Copyright notice
Sources += copy.tex

## Directory-specific latex commands
## I am using the pop.tex that is here and which is suspiciously similar to 
## makestuff/lect/pop.tex; unify or otherwise figure out
## I think the lect/ version is in other 3SS directories
Sources += pop.tex localcomm.tex

######################################################################

Sources += $(wildcard *.pl)

## Poll conversion
## Use semi-colons for MC
## | for separation (or ?; will that work for pdf outputs?)
Ignore += *.poll.csv
%.poll.csv: %.dmu pollcsv.pl
	$(PUSH)

######################################################################

## Video manipulation

Ignore += video
video/%: video
video: dir = ~/Dropbox/courses/3SS/2021/videos/
video:
	$(linkdirname)

Ignore += *.mp4

## Edit the stylus/fangirl lecture
0122.1.mp4: video/0122.mp4
	ffmpeg -y -i $< -ss 7 -to 792 -acodec copy $@
0122.2.mp4: video/0122.mp4
	ffmpeg -y -i $< -ss 832 -acodec copy $@

video/0122.edit.mp4: 0122.1.mp4 0122.2.mp4 0122.comb.txt

######################################################################

### Makestuff

Ignore += makestuff
msrepo = https://github.com/dushoff
Makefile: makestuff/02.stamp
makestuff/%.stamp: | makestuff
	- $(RM) makestuff/*.stamp
	cd makestuff && $(MAKE) pull
	touch $@
makestuff:
	git clone --depth 1 $(msrepo)/makestuff

-include makestuff/os.mk
-include makestuff/texj.mk
-include makestuff/webpix.mk
-include makestuff/hotcold.mk
-include makestuff/video.mk
-include makestuff/mirror.mk
## -include makestuff/ldrop.mk

-include makestuff/git.mk
-include makestuff/visual.mk
-include makestuff/projdir.mk
