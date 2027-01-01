#import "@preview/pyrunner:0.3.0" as py

#let kanji-spread(width, str) = {
  let chars = str.clusters()
  box(width: width)[
    #for (i, char) in chars.enumerate() {
      char
      if i < chars.len() - 1 {
        h(1fr)
      }
    }
  ]
}

#let serif = "Hiragino Mincho ProN"
#let sans = "Hiragino Sans"

#let compiled = py.compile(read("table.py"))
#let stroke_thin = 0.5pt
#let stroke_default = 1.3pt
#let 解答欄(source, scope: (:)) = box(eval(
  py.call(compiled, "wrapper", source),
  mode: "code",
  scope: (stroke_default: stroke_default, stroke_thin: stroke_thin, ..scope),
))

#let apply-style(body) = {
  set text(font: sans, lang: "ja", weight: 400, size: 16.5pt)

  set page(
    footer: context [
      #set align(center)
      #set text(font: serif, lang: "ja", size: 12pt)
      ―#counter(page).display()―
    ],
    margin: (top: 2cm, left: 3cm, right: 3cm, bottom: 2cm),
  )

  set par(spacing: 2.5em)
  show table: set block(above: 0pt)

  body
}

#let 問(title) = {
  box(move(dx: -2.5em, title))
  linebreak()
}

#let gen_page_called = state("gen_page_called", false)
#let gen_page(title, body) = {
  context {
    gen_page_called.update(true)
    if gen_page_called.get() { pagebreak() }
  }
  set page(
    header: align(center)[
      #text(font: serif, lang: "ja", size: 17pt)[#kanji-spread(9em, "解答用")]
    ],
  )
  問[
    #set text(size: 17pt)
    化学問題 #text(font: serif)[#numbering("I", title)]
    #v(1.5em)
  ]
  body
  pagebreak()
  set page(
    header: align(center)[#text(font: serif, lang: "ja", size: 17pt)[#kanji-spread(9em, "下書き用")]],
  )
}
