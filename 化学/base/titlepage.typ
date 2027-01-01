#import "base/utils.typ": wareki

#let titlepage(year) = [
  // A4縦。各要素はページ左上を原点として絶対配置しています。

  #set page(
    paper: "a4",
    margin: 0pt,
  )

  #set text(
    font: "Hiragino Mincho ProN",
    lang: "ja",
    fill: black,
    weight: "regular",
  )

  // 配置用関数。
  // frameの内部で使用する場合、座標はframeの左上からの相対座標。
  #let put(x, y, body, size: 9pt, ..args) = {
    place(top + left, dx: x, dy: y)[
      #text(size: size, ..args)[#body]
    ]
  }

  // 枠と内部要素をまとめて配置する関数。
  // body内のputは枠に対する相対座標で配置される。
  #let frame(x, y, w, h, body) = {
    place(top + left, dx: x, dy: y)[
      #box(width: w, height: h)[
        #rect(
          width: w,
          height: h,
          fill: none,
          stroke: 0.9pt + black,
        )
        #body
      ]
    ]
  }

  // ------------------------------------------------------------------
  // 上部の年度表示・表題
  // ------------------------------------------------------------------
  #let date = datetime(year: year, month: 2, day: 1)
  #let date_wareki = wareki(date)
  #let year_text = [〔#box[#date_wareki.name.first()]#box[#date_wareki.year]前〕]
  #put(32.5mm, 16.7mm, year_text, size: 14pt)
  #put(155.0mm, 16.7mm, year_text, size: 14pt)

  #put(33.8mm, 36.7mm, [化学解答用紙], size: 22pt, tracking: 8.4pt, weight: "extrabold")
  #put(142mm, 36.7mm, size: 22pt, tracking: 14.5mm, weight: "extrabold")[化学]

  // ------------------------------------------------------------------
  // 整理番号欄
  // ------------------------------------------------------------------
  #frame(46.9mm, 75.7mm, 113.2mm, 15.2mm)[
    #put(1.8mm, 1.1mm, [※], size: 7pt)
    #put(5.2mm, 3.8mm, [#set par(leading: 1em); 整理\ 番号], tracking: 1em)

    #put(61.5mm, 1.1mm, [※], size: 7pt)
    #put(65.3mm, 3.8mm, [#set par(leading: 1em); 整理\ 番号], tracking: 1em)
  ]

  // ------------------------------------------------------------------
  // 学部名欄
  // ------------------------------------------------------------------
  #frame(46.9mm, 96.1mm, 50.9mm, 15.1mm)[
    #put(5.2mm, 2.2mm, [学部名])
    #put(41.4mm, 8.7mm, [学部])
  ]

  #frame(106.9mm, 96.1mm, 53.1mm, 15.1mm)[
    #put(5.3mm, 2.2mm, [学部名])
    #put(41.1mm, 8.7mm, [学部])
  ]

  // ------------------------------------------------------------------
  // 受験番号欄
  // ------------------------------------------------------------------
  #frame(106.9mm, 116.4mm, 53.1mm, 15.2mm)[
    #put(5.3mm, 3.8mm, [#set par(leading: 1em); 受験\ 番号], tracking: 1em)
    #put(47.8mm, 7.7mm, [番])
  ]

  // ------------------------------------------------------------------
  // 氏名欄
  // ------------------------------------------------------------------
  #frame(106.9mm, 137.2mm, 73.3mm, 15.2mm)[
    #put(5.3mm, 6.5mm, [氏名], tracking: 1em)
  ]

  // ------------------------------------------------------------------
  // 注意書き
  // ------------------------------------------------------------------
  #put(27.6mm, 140.0mm, [（注意）])
  #put(33.7mm, 143.8mm, [1. ※欄は記入しないこと。])
  #put(33.7mm, 147.7mm, [2. 解答用紙は，表紙のほかに3枚ある。])

]
