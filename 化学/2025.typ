#import "preamble.typ": *

#show: apply-style

#let answer-grid(
  cols: 12,
  rows: 3,
  cell-size: 1.15cm,
  outer-stroke: stroke_default,
  inner-stroke: (paint: black, thickness: 0.75pt, dash: "dashed"),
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
    #table(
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
  #解答欄("100% 7em イ|[], 100% 7em ウ|[]")

  #問[問6]
  #解答欄("100% auto （ⅰ）||{100% 4em エ|[], 100% 4em オ|[], 100% 4em カ|[]}")

  #解答欄("100% auto （ⅱ）||[]`#answer-grid(cols: 10, rows: 6, cell-size: 1fr)`", scope: (answer-grid: answer-grid))
]
