// Single-page resume in red, white and blue, for Hong Kong.
//   header: full-bleed split band: name, headline and subheadline on blue,
//           contact on red, the red block lined up over the rail
//   then:   the summary, full width
//   left:   the experience timeline (red rings on a blue line), then
//           personal projects
//   right:  a rail with skills, education and interests
//   below:  "Why I'm a fit", a plain full-width section with the personalized
//           points
// and, if set, a one-line disclaimer in the bottom margin. Any company from the
// experience list mentioned in the summary or the fit points is set in bold
// blue. Red is never used for text, only for the contact block, the bars beside
// section titles and the timeline rings; blue leads.
//
// Data arrives as a JSON string in `sys.inputs.data` (see render.py). Compiled
// on its own it falls back to mock.yaml, so the layout can be iterated on with:
//   typst watch templates/red-white-blue/resume.typ --font-path fonts --ignore-system-fonts
//
// ATS notes: keep tracking <= 0.08em (wider tracking is extracted as
// "S P A C E D" text), ligatures off ("ﬁ" glyphs break keyword matching),
// hyphenation off ("Type-Script" breaks it too) and kerning off (Space
// Grotesk tightens "tt" enough that some parsers read "cut ting"). Text order
// follows source order: the header (name, then contact), the summary, the
// main column, the rail, then the fit section. The header's colour blocks are
// grid cell fills, so the text in them is ordinary flowing text.

#let data = if "data" in sys.inputs {
  json(bytes(sys.inputs.data))
} else {
  yaml("mock.yaml")
}

// White on blue and white on red are both 5.8:1, as are blue and red on white.
#let white = rgb("#ffffff") // page background, header text
#let blue = rgb("#3063ba")  // name block, section titles, timeline line, companies
#let red = rgb("#b63831")   // contact block, title bars, timeline rings: never text
#let ink = rgb("#252525")   // body text
// The palette's grey (#999999) is 2.8:1 on white, too faint to read; this is it
// darkened to 6.7:1, for secondary text.
#let muted = rgb("#5c5c5c") // dates, labels, subheadings

#let font = "Space Grotesk"

// Page geometry. The rail's width and gutter also place the header's split, so
// the red contact block sits over the rail.
#let margin-x = 0.5in
#let margin-top = 0.45in
#let rail-width = 2.1in
#let gutter = 0.3in
// Room between the header's text and the edges of its colour blocks.
#let band-pad = 0.22in

#let get(d, key) = d.at(key, default: none)
// YAML turns values like `2016` into numbers; text needs strings.
#let txt(v) = if type(v) == str { v } else { str(v) }

#set document(title: data.name + " – Resume", author: data.name)
#set page(
  paper: "us-letter",
  margin: (x: margin-x, top: margin-top, bottom: 0.45in),
  fill: white,
)
// The disclaimer sits in the bottom margin as a footer, so it never takes room
// from the columns or pushes the resume onto a second page.
#set page(footer: if get(data, "disclaimer") != none {
  text(size: 7pt, weight: "bold", tracking: 0.06em, fill: blue, "DISCLAIMER")
  h(6pt)
  text(size: 7.5pt, fill: muted, txt(data.disclaimer))
})
#set text(
  font: font,
  size: 8.75pt,
  fill: ink,
  kerning: false,
  ligatures: false,
  hyphenate: false,
)
#set par(leading: 0.55em, spacing: 0.55em)
#set list(indent: 0pt, body-indent: 5pt, spacing: 0.4em)
#set heading(bookmarked: false)
#show heading: it => block(above: 0pt, below: 0pt, it.body)

// ---------- Shared pieces ----------

// A blue title with a short red bar on its left.
#let section-title(title) = block(sticky: true, below: 6pt, grid(
  columns: (3.5pt, 1fr),
  column-gutter: 6pt,
  align: horizon,
  rect(width: 3.5pt, height: 10pt, fill: red),
  heading(level: 2, text(size: 10pt, weight: "bold", tracking: 0.06em, fill: blue, upper(title))),
))

#let label(body) = text(size: 7pt, tracking: 0.06em, fill: muted, upper(body))

// Shrinks a value such as an email or URL to fit on one line instead of
// wrapping: a line break inside an address splits it in extracted text.
// Below 80% it would be unreadable, so a value that still doesn't fit wraps.
#let fit(body) = layout(size => {
  let scale = calc.max(0.8, size.width / measure(body).width)
  if scale >= 1 { body } else { text(size: 1em * scale, body) }
})

// Sets every mention of the given names in bold blue. The text itself is
// unchanged, so extracted text reads as a plain sentence.
#let emphasize(s, names) = {
  let parts = (s,)
  // Longest first, so a name that contains another is matched whole.
  for name in names.sorted(key: n => -n.len()) {
    parts = parts
      .map(p => if type(p) == str {
        p.split(name).intersperse(text(weight: "bold", fill: blue, name))
      } else { (p,) })
      .flatten()
  }
  parts.join()
}

#let companies = data.experience.map(e => txt(e.heading)).dedup()

// ---------- Header ----------

// Name, headline and subheadline on blue; contact on red. The band bleeds to
// the page edges (the negative padding undoes the page margins) and grows with
// its content, which is centred between equal padding top and bottom.
#let header = {
  let name-cell = {
    text(size: 34pt, weight: "bold", tracking: -0.02em, data.name)
    let headline = get(data, "headline")
    let subheadline = get(data, "subheadline")
    if headline != none {
      v(-5pt)
      text(size: 12pt, tracking: 0.08em, upper(headline))
    }
    if subheadline != none {
      v(if headline != none { -3pt } else { -5pt })
      text(size: 9.5pt, subheadline)
    }
  }
  let contact-cell = grid(
    columns: (auto, 1fr),
    column-gutter: 6pt,
    row-gutter: 4.5pt,
    ..data.contact.map(c => (
      text(size: 6.5pt, tracking: 0.06em, upper(c.label)),
      fit(if get(c, "href") != none { link(c.href, txt(c.value)) } else { txt(c.value) }),
    )).flatten()
  )
  // The red block starts half a gutter before the rail.
  let blue-width = 8.5in - margin-x - rail-width - gutter / 2
  pad(x: -margin-x, top: -margin-top, grid(
    columns: (blue-width, 1fr),
    fill: (blue, red),
    align: horizon,
    inset: (x, y) => (
      left: if x == 0 { margin-x } else { gutter / 2 },
      right: if x == 0 { 0.2in } else { margin-x },
      y: band-pad,
    ),
    text(fill: white, name-cell),
    text(fill: white, size: 8pt, contact-cell),
  ))
}

#let summary = if get(data, "summary") != none {
  par(justify: true, text(size: 9.5pt, emphasize(txt(data.summary), companies)))
}

// ---------- Main column ----------

#let entry(e) = block(breakable: false, width: 100%, {
  // A red ring on the blue line, filled white so the line stops at its edge.
  place(dx: -12.5pt, dy: 2pt, circle(radius: 3pt, fill: white, stroke: 1.5pt + red))
  grid(
    columns: (1fr, auto),
    column-gutter: 6pt,
    text(size: 9.5pt, weight: "bold", e.heading),
    if get(e, "dates") != none { text(size: 8pt, fill: muted, txt(e.dates)) },
  )
  if get(e, "subheading") != none {
    v(-2pt)
    text(fill: muted, {
      e.subheading
      if get(e, "location") != none [ · #e.location]
    })
  }
  if get(e, "bullets") != none and e.bullets.len() > 0 {
    v(1pt)
    list(..e.bullets.map(txt))
  }
})

#let experience = {
  section-title("Experience")
  let entries = data.experience.map(entry).join(v(8pt))
  pad(left: 3pt, block(inset: (left: 9.5pt), stroke: (left: 1.5pt + blue), entries))
}

// Personal projects: name (and link, if any) over its bullets. Each project
// stays whole, so its name never ends a page without its bullets.
#let projects() = {
  section-title(if data.projects.len() == 1 { "Personal project" } else { "Personal projects" })
  data.projects.map(p => block(breakable: false, width: 100%, {
    text(size: 9.5pt, weight: "bold", txt(p.name))
    if get(p, "url") != none {
      h(6pt)
      text(size: 8pt, fill: muted, link(p.href, txt(p.url)))
    }
    if p.bullets.len() > 0 {
      v(1pt)
      list(..p.bullets.map(txt))
    }
  })).join(v(8pt))
}

#let main-column = {
  experience
  if get(data, "projects") != none and data.projects.len() > 0 {
    v(12pt)
    projects()
  }
}

// ---------- Rail ----------

#let rail = {
  if get(data, "skills") != none and data.skills.len() > 0 {
    section-title("Skills")
    for g in data.skills {
      label(g.name)
      linebreak()
      // Each item stays on one line ("CSS/SCSS", not "CSS/" + "SCSS"), so
      // lines only break between items.
      g.items.map(i => box(txt(i))).join(", ")
      v(6pt)
    }
  }

  if get(data, "education") != none and data.education.len() > 0 {
    v(6pt)
    section-title("Education")
    data.education.map(e => {
      txt(e.heading)
      if get(e, "subheading") != none { linebreak(); txt(e.subheading) }
      if get(e, "dates") != none { linebreak(); text(size: 8pt, fill: muted, txt(e.dates)) }
    }).join(v(6pt))
  }

  if get(data, "interests") != none {
    v(12pt)
    section-title("Interests")
    text(size: 7.75pt, txt(data.interests))
  }
}

// ---------- Below the columns ----------

// The points written for this application: a plain section like the others,
// with any company it mentions highlighted.
#let fit-section() = block(width: 100%, {
  section-title("Why I'm a fit")
  let note = data.personalized
  if type(note) == array {
    list(..note.map(p => emphasize(txt(p), companies)))
  } else {
    emphasize(txt(note), companies)
  }
})

// ---------- Page ----------

#header
#v(0.16in)
#summary
#v(14pt)
#grid(
  columns: (1fr, rail-width),
  column-gutter: gutter,
  main-column, rail,
)
#if get(data, "personalized") != none {
  v(12pt)
  fit-section()
}
