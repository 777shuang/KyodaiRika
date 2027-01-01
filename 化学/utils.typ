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

#let wareki(date) = {
  let eras = (
    (name: "令和", start: datetime(year: 2019, month: 5, day: 1), base: 2018),
    (name: "平成", start: datetime(year: 1989, month: 1, day: 8), base: 1988),
    (name: "昭和", start: datetime(year: 1926, month: 12, day: 25), base: 1925),
    (name: "大正", start: datetime(year: 1912, month: 7, day: 30), base: 1911),
    (name: "明治", start: datetime(year: 1868, month: 1, day: 25), base: 1867),
  )

  let era = eras.find(e => date >= e.start)

  if era == none {
    return none
  }

  let n = date.year() - era.base

  (
    name: era.name,
    year: n,
    year_text: if n == 1 { "元" } else { str(n) },
  )
}
