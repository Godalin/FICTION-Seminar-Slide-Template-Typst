// main theme
#import "@preview/touying:0.7.4": *
#import themes.simple: *

// theorems
#import "@preview/theorion:0.6.0": *
#import cosmos.fancy: *

// the logo
#let combined_logo = {
  box(image("./logos/zju_horizontal-logo.svg", height: 40pt))
  h(10pt)
  box(rect(height: 40pt, width: 2pt, stroke: 0pt, fill: black))
  h(10pt)
  box(pad(top: 5pt, bottom: 5pt,
    image("./logos/FICTION-logo.svg", height:30pt)))
}

// Keep each email with its author as the centered byline wraps.
#let author-credit(author) = {
  let email = author.at("email", default: none)
  let weight = if author.at("presenter", default: false) { "bold" } else { "regular" }
  box(baseline: 100%, inset: (x: 10pt, y: 4pt), stack(dir: ttb, spacing: 10pt,
    align(center, text(size: 23pt, weight: weight, author.name)),
    ..(if email == none { () } else {
      (align(center, link("mailto:" + email, text(size: 15pt, fill: luma(85), email))),)
    }),
  ))
}

#let seminar(
  title: "",
  subtitle: none,
  short-title: none,
  authors: (),
  date: none,
  outline_: true,
  body
) = {

  set raw(syntaxes: ("rocq.sublime-syntax",))
  set document(author: authors.map(a => a.name), title: title)

  show heading.where(level: 2): []

  set text(font: ("Libertinus Serif", "Songti SC"), lang: "zh")
  set par(justify: true)

  // Keep the seminar logo at its original hand-tuned page position.
  set page(background: place(right + top,
    dx: -10pt, dy: 10pt,
    context if here().page() != 1 {
      combined_logo
    }))

  show outline: set heading(level: 2)
  show bibliography: set heading(level: 2)
  show link: set text(fill: blue)

  show figure: set align(center)

  show: simple-theme.with(
    aspect-ratio: "4-3",
    ..(if short-title == none { (:) } else { (header: short-title,) }),
    footer: [FICTION Seminar /
      #date / Zhejiang University],

    // Use an absolute title size. Touying's default is 1.2em, which makes a
    // slide title inherit the previous slide's local body-text size.
    subslide-preamble: block(
      below: 1.5em,
      text(size: 30pt, weight: "bold",
        utils.display-current-heading(level: 2)),
    ),

    // freeze the theorem counter
    config-common(frozen-counters: (theorem-counter,)),
    // Preserve Touying's original title/body structure and title typography;
    // only begin the page content below the fixed logo.
    config-page(margin: (
      top: 2.3em,
      right: 2em,
      bottom: 2em,
      left: 2em,
    )),
  )

  // theorems
  show: show-theorion

  // Title row.
  title-slide[
    #v(2fr)
    #show heading.where(level: 1): set text(size: 38pt)
    #set par(justify: false)
    = #title

    #(if subtitle != none {
      set text(size: 30pt, weight: "black")
      subtitle
    })

    #v(3fr)

    #if authors.len() > 0 {
      align(center, authors.map(author-credit).join([ ]))
    }
    #date

    #v(1fr)

    #combined_logo

    #v(1fr)
  ]

  // the outline slide
  if outline_ {
    slide[
      #set align(horizon)
      #outline(indent: 1em, title: "Outline",
        target: heading.where(level: 2))
    ]
  }

  // for the body
  body
}



// theorem functions
#let citation(lab, supplement: none) = {
  set text(size: 14pt, fill: gray)
  cite(lab, form: "full", style: "springer-basic",
    supplement: supplement)
}
