#!/usr/bin/env python3
"""Writes the hosted legal pages in docs/ from Parla/Services/LegalInfo.swift.

The app shows the same text, so edit LegalInfo.swift and run this script again:

    python3 docs/generate_legal.py
"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = ROOT / "Parla" / "Services" / "LegalInfo.swift"
OUT = ROOT / "docs"

PAGES = {
    "privacy": ("PRIVACY_POLICY.md", "Privacy policy"),
    "terms": ("TERMS_OF_USE.md", "Terms of use"),
    "refunds": ("REFUND_POLICY.md", "Refund policy"),
    "cookies": ("COOKIE_POLICY.md", "Cookie policy"),
    "licenses": ("LICENSES.md", "Open-source licenses"),
    "business": ("BUSINESS_DETAILS.md", "Business and support"),
}


def read_constants(text):
    values = {}
    for name, value in re.findall(r'static let (\w+) = "([^"]*)"', text):
        values[name] = value
    values["minimumAge"] = re.search(r"static let minimumAge = (\d+)", text).group(1)
    return values


def unescape(line, constants):
    def interpolate(match):
        return constants.get(match.group(1), match.group(0))

    line = re.sub(r"\\\(LegalInfo\.(\w+)\)", interpolate, line)
    line = re.sub(r"\\\((\w+)\)", interpolate, line)
    line = re.sub(r"\\u\{([0-9A-Fa-f]+)\}", lambda m: chr(int(m.group(1), 16)), line)
    return line.replace('\\"', '"')


def parse_pages(text, constants):
    pages = {}
    for key in PAGES:
        block = re.search(rf"static let {key}: \[LegalSection\] = \[(.*?)\n    \]", text, re.S)
        if not block:
            continue
        sections = []
        for title, body in re.findall(r'LegalSection\(title: "([^"]*)", body: \[(.*?)\]\)', block.group(1), re.S):
            paragraphs = []
            for raw in re.findall(r'^\s*"(.*)",?\s*$', body, re.M):
                for piece in unescape(raw, constants).split("\\n"):
                    paragraphs.append(piece)
            sections.append((unescape(title, constants), paragraphs))
        pages[key] = sections
    return pages


def render(title, sections):
    lines = [f"# Parla {title}", ""]
    for heading, paragraphs in sections:
        lines += [f"## {heading}", ""]
        for paragraph in paragraphs:
            if paragraph.startswith("•"):
                lines.append(f"- {paragraph[1:].strip()}")
            else:
                if lines[-1].startswith("- "):
                    lines.append("")
                lines.append(paragraph)
                lines.append("")
        if lines[-1].startswith("- "):
            lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def main():
    text = SOURCE.read_text(encoding="utf-8")
    constants = read_constants(text)
    pages = parse_pages(text, constants)
    for key, (filename, title) in PAGES.items():
        if key not in pages:
            raise SystemExit(f"missing section block for {key}")
        page = render(title, pages[key])
        if "\\(" in page:
            raise SystemExit(f"unresolved value in {filename}")
        if key == "licenses":
            page += "\n## Full license texts\n\n"
            for name, file in re.findall(r'LicenseFile\(title: "([^"]*)", file: "([^"]*)"\)', text):
                page += f"- [{name}](../Parla/Licenses/{file}.txt)\n"
        (OUT / filename).write_text(page, encoding="utf-8")
        print(f"wrote docs/{filename}")


if __name__ == "__main__":
    main()
