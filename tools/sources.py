import re
from dataclasses import dataclass

COMMENT = re.compile(r"//[^\n]*|/\*.*?\*/", re.DOTALL)
QUOTED = re.compile(r"\"(?:\\.|[^\"\\\n])*\"|'(?:\\.|[^'\\\n])*'")
PATTERN = re.compile(r"/(?:\\.|\[(?:\\.|[^\]\\\n])*\]|[^/\\\n\[])+/[a-z]*")
BEFORE_PATTERN = "(,=:?&|["
TRANSLATION = re.compile(r"\bLang\.(tr|many|date)\(|(?<![\w.])(tr)\((?!sentence)")
KEY_ARGUMENT = {"tr": 0, "many": 2, "date": 1}
ESCAPES = {"n": "\n", "t": "\t"}
OPENING = "([{"
CLOSING = ")]}"


@dataclass(frozen=True)
class Literal:
    value: str
    line: int
    start: int
    end: int

    def within(self, span):
        return span[0] <= self.start and self.end <= span[1]


def unescape(text):
    return re.sub(r"\\(.)", lambda found: ESCAPES.get(found[1], found[1]), text)


def line_of(text, position):
    return text.count("\n", 0, position) + 1


class Script:
    def __init__(self, text):
        self.text = text
        self.comments = []
        self.literals = []
        self._code = list(text)
        position = 0
        while position < len(text):
            position = self._scan(position)
        self.code = "".join(self._code)

    def _blank(self, start, end):
        self._code[start:end] = " " * (end - start)

    def _keep(self, value, start, end):
        self.literals.append(Literal(value, line_of(self.text, start), start, end))

    def _starts_pattern(self, position):
        return "".join(self._code[max(0, position - 40) : position]).rstrip(" ")[-1:] in tuple(BEFORE_PATTERN)

    def _scan(self, position):
        if comment := COMMENT.match(self.text, position):
            self.comments.append((line_of(self.text, position), comment.group()))
            self._blank(*comment.span())
            return comment.end()
        if quoted := QUOTED.match(self.text, position):
            self._keep(unescape(quoted.group()[1:-1]), *quoted.span())
            self._blank(*quoted.span())
            return quoted.end()
        if self.text[position] == "`":
            return self._scan_template(position)
        if self.text[position] == "/" and self._starts_pattern(position) and (pattern := PATTERN.match(self.text, position)):
            self._blank(*pattern.span())
            return pattern.end()
        return position + 1

    def _scan_template(self, start):
        written, position = [], start + 1
        while self.text[position] != "`":
            if self.text.startswith("${", position):
                end = self._scan_block(position + 2)
                self._blank(position, position + 2)
                self._blank(end - 1, end)
                position = end
            elif self.text[position] == "\\":
                written.append(unescape(self.text[position : position + 2]))
                self._blank(position, position + 2)
                position += 2
            else:
                written.append(self.text[position])
                self._blank(position, position + 1)
                position += 1
        self._blank(start, start + 1)
        self._blank(position, position + 1)
        self._keep("".join(written), start, position + 1)
        return position + 1

    def _scan_block(self, position):
        depth = 0
        while depth or self.text[position] != "}":
            depth += (self.text[position] == "{") - (self.text[position] == "}")
            position = self._scan(position)
        return position + 1

    def _arguments(self, start):
        depth, begin, arguments = 0, start, []
        for position in range(start, len(self.code)):
            character = self.code[position]
            if character in CLOSING and depth == 0:
                return [*arguments, (begin, position)]
            if character == "," and depth == 0:
                arguments.append((begin, position))
                begin = position + 1
            depth += (character in OPENING) - (character in CLOSING)
        return arguments

    def _translations(self):
        for call in TRANSLATION.finditer(self.code):
            arguments = self._arguments(call.end())
            yield (call.end(), arguments[-1][1]), arguments[KEY_ARGUMENT[call[1] or call[2]]]

    def keys(self):
        spans = [key for _, key in self._translations()]
        return [literal for literal in self.literals if any(map(literal.within, spans))]

    def untranslated(self):
        spans = [call for call, _ in self._translations()]
        return [literal for literal in self.literals if not any(map(literal.within, spans))]
