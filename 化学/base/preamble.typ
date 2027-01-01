#import "@preview/pyrunner:0.3.0" as py
#import "utils.typ": kanji-spread
#import "titlepage.typ": titlepage

#let serif = "Hiragino Mincho ProN"
#let sans = "Hiragino Sans"

#let stroke_thin = 0.5pt
#let stroke_default = 1.3pt
#let answer-grid(
  cols,
  chars,
  outer-stroke: stroke_default,
  inner-stroke: (paint: black, thickness: stroke_thin, dash: "dashed"),
  answers: (),
) = {
  assert(cols > 0, message: "cols must be a positive integer")
  assert(chars > 0, message: "chars must be a positive integer")
  assert(answers.len() <= chars, message: "answers cannot contain more entries than chars")

  let rows = calc.ceil(chars / cols)
  let last-col = calc.rem(chars - 1, cols)
  let cells = range(chars).map(i => {
    let text = if i < answers.len() {
      answers.at(i)
    } else {
      ""
    }
    align(center + horizon, text)
  })

  block(breakable: false)[
    #layout(size => {
      let cell-size = size.width / cols

      table(
        columns: (cell-size,) * cols,
        rows: (cell-size,) * rows,
        inset: 0pt,
        align: center + horizon,
        stroke: (x, y) => (
          left: if x == 0 { outer-stroke } else { inner-stroke },
          right: if x == cols - 1 or (y == rows - 1 and x == last-col) {
            outer-stroke
          } else {
            inner-stroke
          },
          top: if y == 0 { outer-stroke } else { inner-stroke },
          bottom: if y == rows - 1 { outer-stroke } else { inner-stroke },
        ),
        ..cells,
      )
    })
  ]
}

#let compiled = py.compile(read("table.py"))
#let 解答欄(source, scope: (:)) = box(eval(
  py.call(compiled, "wrapper", source),
  mode: "code",
  scope: (stroke_default: stroke_default, stroke_thin: stroke_thin, answer-grid: answer-grid, ..scope),
))

#let apply-style(body, year: 2000) = {
  set document(date: none)

  titlepage(year)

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

#let gen_page(title, body) = {
  pagebreak()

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
