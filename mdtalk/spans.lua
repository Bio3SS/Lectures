-- LaTeX for the span classes in dmu.format, and some figure handling
-- Colours are defined in talkdir/colors.tex

local wrap = {
	answer = {"{\\color{blue} ", "}"},
	poll = {"{\\color{pollcolor} ", "}"},
	short = {"{\\color{shortcolor}\\sl ", "}"},
	oldshort = {"{\\color{oldshortcolor}\\sl ", "}"},
	shortclass = {"{\\color{shortcolor} ", "}"},
	change = {"{\\color{red}", "}"},
	correction = {"{\\color{orange}", "}"},
	link = {"{\\color{linkcolor}", "}"},
	strike = {"\\sout{", "}"},
	uline = {"\\underline{", "}"},
	small = {"{\\small ", "}"},
	uncover = {"\\uncover<+->{", "}"},
}

-- Wrap for every class, the first class innermost
function Span(el)
	if el.classes:includes("emph") then
		el.classes = el.classes:filter(function(c) return c ~= "emph" end)
		el.content = {pandoc.Emph(el.content)}
	end
	if not FORMAT:match("latex") and not FORMAT:match("beamer") then return end
	local out = el.content
	local found = false
	for _, c in ipairs(el.classes) do
		local w = wrap[c]
		if w then
			found = true
			local new = pandoc.Inlines{pandoc.RawInline("latex", w[1])}
			new:extend(out)
			new:insert(pandoc.RawInline("latex", w[2]))
			out = new
		end
	end
	if found then return out end
end

-- Old format set every column in \small
function Div(el)
	if el.classes:includes("column") then
		el.content:insert(1, pandoc.RawBlock("latex", "\\small"))
		return el
	end
end

-- Pandoc sizes percentages against \textheight and \linewidth
local function size(v, len)
	local p = v:match("^([%d.]+)%%$")
	if p then return tonumber(p) / 100 .. len end
	return v
end

-- With both width and height, keep the aspect ratio (fit the box)
function Image(el)
	if not FORMAT:match("latex") and not FORMAT:match("beamer") then return end
	local w, h = el.attributes.width, el.attributes.height
	if w and h then
		return pandoc.RawInline("latex", "\\includegraphics[width="
			.. size(w, "\\linewidth") .. ",height=" .. size(h, "\\textheight")
			.. ",keepaspectratio]{" .. el.src .. "}")
	end
end

-- Centre an image that is alone in its paragraph
function Para(el)
	if not FORMAT:match("latex") and not FORMAT:match("beamer") then return end
	local c = el.content
	if #c == 1 and (c[1].t == "Image"
		or (c[1].t == "RawInline" and c[1].text:match("^\\includegraphics"))) then
		c:insert(1, pandoc.RawInline("latex", "\\hfill"))
		c:insert(pandoc.RawInline("latex", "\\hfill\\mbox{}"))
		return el
	end
end

-- Incremental output (final): reveal and alert items one at a time, as the old !BIZ did,
-- and end each frame with an empty step, as the old !ESL did (so the last item is un-alerted)
-- Turned on by pandoc -M incremental=true

local incremental = false

local function bullets(el)
	local out = {pandoc.RawBlock("latex", "\\begin{itemize}[<+-| alert@+>]")}
	for _, item in ipairs(el.content) do
		table.insert(out, pandoc.RawBlock("latex", "\\item"))
		for _, b in ipairs(item) do table.insert(out, b) end
	end
	table.insert(out, pandoc.RawBlock("latex", "\\end{itemize}"))
	return out
end

local function frames(doc)
	local out, inframe = {}, false
	local stop = pandoc.RawBlock("latex", "\\uncover<+->{\\mbox{}}")
	for _, b in ipairs(doc.blocks) do
		if b.t == "Header" and b.level <= 3 then
			if inframe then table.insert(out, stop) end
			inframe = (b.level == 3)
		end
		table.insert(out, b)
	end
	if inframe then table.insert(out, stop) end
	doc.blocks = out
	return doc
end

local base = {Span = Span, Div = Div, Image = Image, Para = Para}

return {
	{Meta = function(m) incremental = m.incremental and true or false end},
	base,
	{BulletList = function(el) if incremental then return bullets(el) end end},
	{Pandoc = function(doc) if incremental then return frames(doc) end end},
}
