import re
from dataclasses import dataclass
from enum import StrEnum


@dataclass
class Token:
    type: str
    value: str


PATTERN = re.compile(
    r"""(?P<NUMBER>\d+\S+\s)
    | (?P<DOUBLE_PIPE>\|\|)
    | (?P<PIPE>\|)
    | (?P<BLANK>\[(?:\d+(?:\.\d+)?[A-Za-z%]+)?\])
    | (?P<TEXT>[^|\[\]\s]+)
    """,
    re.VERBOSE,
)


def tokenize(source: str) -> list[Token]:
    tokens = []
    pos = 0

    while pos < len(source):
        if source[pos].isspace():
            pos += 1
            continue

        match = PATTERN.match(source, pos)

        if not match:
            raise SyntaxError(f"Unexpected character at {pos}: {source[pos]!r}")

        kind = match.lastgroup
        value = match.group(kind) or ""

        tokens.append(Token(kind, value))
        pos = match.end()

    return tokens


class Stroke(StrEnum):
    NONE = "none"
    THIN = "0.5pt"
    DEFAULT = "1.3pt"


@dataclass
class Cell:
    label: str
    width: str
    top = Stroke.DEFAULT
    bottom = Stroke.DEFAULT
    left = Stroke.DEFAULT
    right = Stroke.NONE

    def __str__(self):
        strokes = []
        for name, value in [
            ("top", self.top),
            ("borrom", self.bottom),
            ("left", self.left),
            ("right", self.right),
        ]:
            if value != Stroke.DEFAULT:
                strokes.append(f"{name}: {value}")

        stroke = f"stroke: ({", ".join(strokes)})" if len(strokes) > 0 else ""
        return f"table.cell({stroke})[{self.label}]"


class Table:
    def __init__(self, source: str):
        self.cells: list[Cell] = []
        self.width = ""
        self.height = ""

        tokens = tokenize(source)
        i = 0
        while i < len(tokens):
            token = tokens[i]
            match token.type:
                case "TEXT":
                    self.cells.append(Cell(token.value, f"""3em"""))
                case "PIPE":
                    self.cells[-1].right = Stroke.THIN
                case "DOUBLE_PIPE":
                    self.cells[-1].right = Stroke.DEFAULT
                case "BLANK":
                    m = re.match(r"\[(.*?)\]", token.value)
                    assert m
                    cell = Cell("", m.group(1) or "1fr")
                    if i + 1 < len(tokens) and tokens[i + 1].type == "TEXT":
                        cell.label = tokens[i + 1].value
                        i += 1
                    self.cells.append(cell)
                case "NUMBER":
                    if not self.width:
                        self.width = token.value
                    elif not self.height:
                        self.height = token.value
                case _:
                    pass
            i += 1

        if not self.height:
            self.height = "5em"
        self.cells[-1].right = Stroke.DEFAULT

    def __str__(self):
        table = f"""table(
    columns: ({", ".join([cell.width for cell in self.cells])}),
    stroke: {Stroke.DEFAULT},
    rows: {self.height},
    align: horizon+center,
    {", ".join(map(str, self.cells))}
)"""
        if self.width:
            table = f"block(width: {self.width}, {table})"

        return table


def wrapper(sources: str):
    tables = [str(Table(source)) for source in sources.split(",")]
    if len(tables) > 1:
        return f"""stack(
    dir: ttb,
    spacing: 0pt,{"    \n,".join(tables)}
)"""
    else:
        return tables[0]
