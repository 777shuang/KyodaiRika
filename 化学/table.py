import re
from dataclasses import dataclass
from enum import StrEnum


@dataclass
class Token:
    type: str
    value: str


PATTERN = re.compile(
    r"""(?P<DOUBLE_PIPE>\|\|)
    | (?P<PIPE>\|)
    | (?P<COMMA>,)
    | (?P<BLANK>\[.*?\])
    | (?P<TEXT>(?:`.*?`|[^|,\[\]{}\s]+))
    """,
    re.VERBOSE,
)


def read_group(source: str, start: int) -> tuple[str, int]:
    depth = 0

    for pos in range(start, len(source)):
        if source[pos] == "{":
            depth += 1
        elif source[pos] == "}":
            depth -= 1

            if depth == 0:
                return source[start + 1 : pos], pos + 1

    raise SyntaxError("Unclosed '{'")


def tokenize(source: str) -> list[Token]:
    tokens = []
    pos = 0

    while pos < len(source):
        if source[pos].isspace():
            pos += 1
            continue

        if source[pos] == "{":
            value, pos = read_group(source, pos)
            tokens.append(Token("GROUP", value))
            continue

        if source[pos] == "}":
            raise SyntaxError(f"Unexpected character at {pos}: '}}'")

        match = PATTERN.match(source, pos)

        if not match:
            raise SyntaxError(f"Unexpected character at {pos}: {source[pos]!r}")

        kind = match.lastgroup
        value = match.group(kind) or ""

        tokens.append(Token(kind, value))
        pos = match.end()

    return tokens


def split_tokens(tokens: list[Token]) -> list[list[Token]]:
    if not tokens:
        raise SyntaxError("Empty table definition")

    result = [[]]

    for token in tokens:
        if token.type == "COMMA":
            if not result[-1]:
                raise SyntaxError("Empty table definition before ','")
            result.append([])
        else:
            result[-1].append(token)

    if not result[-1]:
        raise SyntaxError("Empty table definition after ','")

    return result


class Stroke(StrEnum):
    NONE = "none"
    THIN = "stroke_thin"
    DEFAULT = "stroke_default"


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
        return f"table.cell(inset: 0pt,{stroke})[{self.label}]"


class Table:
    def __init__(self, tokens: list[Token]):
        self.cells: list[Cell] = []

        if tokens[0].type != "TEXT" or tokens[1].type != "TEXT":
            raise SyntaxError(
                "DSLは`解答欄1行分の横幅 解答欄1行分の縦幅 解答欄の設定`のように記述しなければなりません"
            )
        self.width = tokens[0].value
        self.height = tokens[1].value
        tokens = tokens[2:]

        i = 0
        while i < len(tokens):
            token = tokens[i]
            match token.type:
                case "TEXT":
                    if m := re.match(r"`(.*)`", token.value):
                        token.value = m.group(1)
                    self.cells.append(Cell(token.value, "3em"))
                case "GROUP":
                    self.cells.append(Cell(f"#{wrapper(token.value)}", "1fr"))
                case "PIPE":
                    if not self.cells:
                        raise SyntaxError("Unexpected '|'")
                    self.cells[-1].right = Stroke.THIN
                case "DOUBLE_PIPE":
                    if not self.cells:
                        raise SyntaxError("Unexpected '||'")
                    self.cells[-1].right = Stroke.DEFAULT
                case "BLANK":
                    m = re.match(r"\[(.*?)\]", token.value)
                    assert m
                    cell = Cell("", m.group(1) or "1fr")
                    if i + 1 < len(tokens) and tokens[i + 1].type == "TEXT":
                        if m := re.match(r"`(.*)`", tokens[i + 1].value):
                            tokens[i + 1].value = m.group(1)
                        cell.label = tokens[i + 1].value
                        i += 1
                    self.cells.append(cell)
                case _:
                    raise SyntaxError(f"Unexpected token: {token.type}")

            i += 1

        if not self.cells:
            raise SyntaxError("Table has no cells")

        self.cells[-1].right = Stroke.DEFAULT

    def __str__(self):
        table = f"""table(
    columns: ({", ".join([cell.width for cell in self.cells])}),
    stroke: {Stroke.DEFAULT},
    rows: {self.height},
    align: horizon+center,
    {", ".join(map(str, self.cells))}
)"""
        if self.width != "100%":
            table = f"block(width: {self.width}, {table})"

        return table


def wrapper(source: str):
    parts = split_tokens(tokenize(source))
    tables = [str(Table(part)) for part in parts]

    if len(tables) > 1:
        return f"""stack(
    dir: ttb,
    spacing: 0pt,{"    \n,".join(tables)}
)"""
    else:
        return tables[0]
