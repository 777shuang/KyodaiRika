#import "preamble.typ": *

#show: apply-style.with(year: 2025)

#let answer-grid(
  cols: 12,
  rows: 6,
  outer-stroke: stroke_default,
  inner-stroke: (paint: black, thickness: stroke_thin, dash: "dashed"),
  answers: (),
) = {
  let total = cols * rows
  let cells = range(total).map(i => {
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
          right: if x == cols - 1 { outer-stroke } else { inner-stroke },
          top: if y == 0 { outer-stroke } else { inner-stroke },
          bottom: if y == rows - 1 { outer-stroke } else { inner-stroke },
        ),
        ..cells,
      )
    })
  ]
}

#gen_page(1)[
  #問[問1]
  #解答欄("100% 4em （ⅰ）|[]||（ⅱ）|[]")

  #問[問2]
  #解答欄("100% 4em （ⅰ）|あ|[]||い|[], 50% 4em （ⅱ）|[]")

  #問[問3]
  #解答欄("100% 7em []")

  #問[問4]
  #解答欄("90% 4em ア|[]||イ|[]||ウ|[], 60% 4em エ|[]||オ|[]")
]

#gen_page(1)[
  #問[問5]
  #解答欄("100% 80% []")
]

#gen_page(1)[
  #問[問6]
  #解答欄("55% 4em カ|[]||キ|[]")

  #問[問7]
  #解答欄("60% 4em A|[], 60% 4em B|[]")
]

#gen_page(2)[
  #問[問1]
  #解答欄("100% 6em ア|[]")

  #問[問2]
  #解答欄("100% 6em []")

  #問[問3]
  #解答欄("100% 3.5em （ⅰ）|[], 100% 3.5em （ⅱ）|[], 100% 3.5em （ⅲ）|[]")

  #問[問4]
  #解答欄("100% 4em （ⅰ）|[]||（ⅱ）|[]")
]

#gen_page(2)[
  #問[問5]
  #解答欄("100% 4.5em イ|[], 100% 4.5em ウ|[]")

  #問[問6]
  #解答欄("100% auto （ⅰ）||{100% 3em エ|[], 100% 3em オ|[], 100% 3em カ|[]}")

  #解答欄("100% auto （ⅱ）||[]`#answer-grid(cols: 10, rows: 6)`", scope: (answer-grid: answer-grid))
]

#gen_page(2)[
  #問[問7]
  #解答欄("100% 80% []")
]

#gen_page(3)[
  #問[問1]
  #解答欄("100% 3em []")

  #問[問2]
  #解答欄("100% 3em []")
]

#gen_page(3)[
  #問[問3]
  #解答欄("80% 9em A|[], 80% 9em B|[], 80% 9em D|[]")

  #問[問4]
  #解答欄("100% 3em []")
]

#gen_page(3)[
  #問[問5]
  #解答欄("80% 9em E|[], 80% 9em H|[]")

  #問[問6]
  #解答欄("100% 9em []")
]

#gen_page(3)[
  #問[問7]
  #解答欄("100% auto （ⅱ）||[]`#answer-grid(cols: 10, rows: 5)`", scope: (answer-grid: answer-grid))
]

#gen_page(4)[
  #問[問1]
  #解答欄("100% 9em []")

  #問[問2]
  #解答欄("100% 4em []")

  #問[問3]
  #解答欄("100% 13em []")
]

#gen_page(4)[
  #問[問4]
  #解答欄("100% 4em （ⅰ）|[]")

  #問[問4]
  #解答欄("100% auto （ⅱ）||[]`#answer-grid(cols: 10, rows: 5)`", scope: (answer-grid: answer-grid))

  #問[問5]
  #解答欄("70% 12em []")
]

#gen_page(4)[
  #問[問6]
  #解答欄("100% 4em []")

  #問[問7]
  #解答欄("100% 4em []")
]
