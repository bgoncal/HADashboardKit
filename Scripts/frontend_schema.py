#!/usr/bin/env python3
"""Reads the dashboard configuration types out of a checkout of home-assistant/frontend.

    python3 Scripts/frontend_schema.py <path to frontend> > Tests/HADashboardKitTests/Fixtures/frontend-schema.json

The result lists every type of card, badge, feature, row, element, view and section the frontend
can build, and every option a dashboard's YAML can carry, by the TypeScript interface that
declares it. The
package's tests hold the model to it (SchemaCoverageTests): an option the frontend declares and
the model does not read fails them, by name. Run it again against a newer frontend to find out
what a release added.
"""
import json
import re
import subprocess
import sys

# The files that declare what a dashboard's configuration can hold.
SOURCES = [
    "src/data/lovelace/config/types.ts",
    "src/data/lovelace/config/view.ts",
    "src/data/lovelace/config/section.ts",
    "src/data/lovelace/config/card.ts",
    "src/data/lovelace/config/badge.ts",
    "src/data/lovelace/config/action.ts",
    "src/data/lovelace/config/strategy.ts",
    "src/panels/lovelace/types.ts",
    "src/panels/lovelace/cards/types.ts",
    "src/panels/lovelace/card-features/types.ts",
    "src/panels/lovelace/badges/types.ts",
    "src/panels/lovelace/heading-badges/types.ts",
    "src/panels/lovelace/elements/types.ts",
    "src/panels/lovelace/entity-rows/types.ts",
    "src/panels/lovelace/header-footer/types.ts",
    "src/panels/lovelace/components/types.ts",
    "src/panels/lovelace/common/validate-condition.ts",
]

# Interfaces of those files that are not configuration: elements, editors, runtime contexts.
NOT_CONFIGURATION = re.compile(
    r"^(Lovelace(Card|Badge|Row|Element|HeaderFooter|HeadingBadge|Layout|GridCard|SectionElement|"
    r"ViewElement|CardFeature|GenericElement)?(Editor|Constructor|Context|HitInfo)?$|"
    r"Lovelace(Card|Badge|Row|Element|HeaderFooter|HeadingBadge|ViewElement|SectionElement|CardFeature)$|"
    r"LovelaceConfigForm|LovelaceCardFeatureEditor|PlantAttributeTarget|ConditionContext|"
    r"LovelaceDashboardBaseConfig|HuiCard.*|.*Element$|LovelaceGenericElementEditor|"
    r"HASSDomEvents|ResolvedZones|LovelacePictureElementEditor|LegacyLovelaceConfig|ConditionalBaseConfig)"
)

# Where the frontend lists the types it can build, by what they are a type of.
REGISTRIES = {
    "card": "create-card-element.ts",
    "badge": "create-badge-element.ts",
    "feature": "create-card-feature-element.ts",
    "row": "create-row-element.ts",
    "element": "create-hui-element.ts",
    "header-footer": "create-header-footer-element.ts",
    "heading-badge": "create-heading-badge-element.ts",
    "section": "create-section-element.ts",
    "view": "create-view-element.ts",
}


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", lambda m: "/*deprecated*/" if "@deprecated" in m.group(0) else "", text, flags=re.S)
    return re.sub(r"//[^\n]*", "", text)


def matching(text, start, opening="{", closing="}"):
    depth = 0
    for index in range(start, len(text)):
        if text[index] == opening:
            depth += 1
        elif text[index] == closing:
            depth -= 1
            if depth == 0:
                return index
    raise ValueError("unbalanced")


def statements(body):
    """The members of an interface body, split where a `;` ends one at the body's own depth."""
    parts, depth, current = [], 0, ""
    for character in body:
        if character in "{([<":
            depth += 1
        elif character in "})]>":
            depth -= 1
        if character == ";" and depth == 0:
            parts.append(current)
            current = ""
        else:
            current += character
    if current.strip():
        parts.append(current)
    return [part.strip() for part in parts if part.strip()]


def fields(body):
    result = {}
    for statement in statements(body):
        deprecated = "/*deprecated*/" in statement
        statement = statement.replace("/*deprecated*/", "").strip()
        match = re.match(r"^([A-Za-z_][A-Za-z0-9_]*)(\??):\s*(.*)$", statement, flags=re.S)
        if not match:
            continue  # index signatures, methods, computed keys
        name, optional, kind = match.group(1), match.group(2) == "?", " ".join(match.group(3).split())
        entry = {"type": kind, "optional": optional}
        if deprecated:
            entry["deprecated"] = True
        # An object written in place carries options of its own.
        inline = re.match(r"^\|?\s*(\{.*\})(\[\])?( \| .*)?$", kind)
        if inline:
            nested = {}
            position = 0
            while True:
                opening = kind.find("{", position)
                if opening < 0:
                    break
                closing = matching(kind, opening)
                nested.update(fields(kind[opening + 1 : closing]))
                position = closing + 1
            if nested:
                entry["fields"] = nested
        result[name] = entry
    return result


def interfaces(text):
    found = {}
    for match in re.finditer(r"(?:export\s+)?interface\s+([A-Za-z0-9_]+)\s*(?:extends\s+([^{]+))?\{", text):
        name = match.group(1)
        opening = match.end() - 1
        closing = matching(text, opening)
        parents = [parent.strip() for parent in (match.group(2) or "").split(",") if parent.strip()]
        found[name] = {"extends": parents, "fields": fields(text[opening + 1 : closing])}
    return found


def unions(text):
    """The named lists of words an option can be one of: `type X = "a" | "b"` and `const X = [..] as const`."""
    found = {}
    for match in re.finditer(r"export\s+type\s+([A-Za-z0-9_]+)\s*=\s*([^;]+);", text):
        words = re.findall(r'"([^"]+)"', match.group(2))
        rest = re.sub(r'"[^"]+"|\||\s', "", match.group(2))
        if words and not rest:
            found[match.group(1)] = words
    for match in re.finditer(r"export\s+const\s+([A-Z0-9_]+)\s*=\s*\[([^\]]+)\]\s*as\s+const", text):
        found[match.group(1)] = re.findall(r'"([^"]+)"', match.group(2))
    return found


def registry(text):
    """The types one `create-*-element.ts` can build: its always-loaded set and its lazy-loaded map."""
    found = []
    for match in re.finditer(r"new Set(?:<[^>]+>)?\(\[([^\]]*)\]\)", text):
        found += re.findall(r'"([^"]+)"', match.group(1))
    for match in re.finditer(r"const LAZY_LOAD_[A-Z]+ = \{", text):
        opening = match.end() - 1
        body = text[opening + 1 : matching(text, opening)]
        found += re.findall(r'^\s*"?([a-z][a-z0-9-]*)"?:\s*\(\)', body, flags=re.M)
    return sorted(set(found))


def main():
    root = sys.argv[1].rstrip("/")
    version = subprocess.run(
        ["git", "-C", root, "describe", "--tags", "--always"], capture_output=True, text=True
    ).stdout.strip()
    schema = {"frontend": version, "types": {}, "interfaces": {}, "unions": {}}
    for kind, source in REGISTRIES.items():
        path = f"{root}/src/panels/lovelace/create-element/{source}"
        schema["types"][kind] = registry(strip_comments(open(path, encoding="utf-8").read()))
    for source in SOURCES:
        text = strip_comments(open(f"{root}/{source}", encoding="utf-8").read())
        for name, interface in interfaces(text).items():
            if NOT_CONFIGURATION.match(name):
                continue
            interface["source"] = source
            schema["interfaces"][name] = interface
        schema["unions"].update(unions(text))
    # Interfaces by name, their options in the order the frontend declares them.
    schema["interfaces"] = dict(sorted(schema["interfaces"].items()))
    schema["unions"] = dict(sorted(schema["unions"].items()))
    json.dump(schema, sys.stdout, indent=2)
    sys.stdout.write("\n")


if __name__ == "__main__":
    main()
