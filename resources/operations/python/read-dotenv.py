# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(text):
    import re
    setting = r"""(?:export[ \t]+)?([A-Za-z_][A-Za-z0-9_]*)[ \t]*="""
    quoted = r"""[ \t]*(?:'([^']*)'|"((?:[^"\\]|\\.)*)")[ \t]*(?:\#[^\n]*)?"""
    plain = r"""(?![ \t]*['"])([^\n]*)"""
    line = re.compile(rf"[ \t]*(?:{setting}(?:{quoted}|{plain})|\#[^\n]*)?(?:\n|\Z)", re.DOTALL)
    escapes = {"n": "\n", "r": "\r", "t": "\t", '"': '"', "\\": "\\"}

    text = re.sub(r"\r+\n", "\n", text.removeprefix("\ufeff"))
    settings, at = {}, 0
    while at < len(text):
        read = line.match(text, at)
        if not read:
            number = text.count("\n", 0, at) + 1
            raise ValueError(f"INVALID_SETTINGS: line {number} cannot be read")
        at = read.end()
        name, single, double, bare = read.groups()
        if single is not None:
            settings[name] = single
        elif double is not None:
            settings[name] = re.sub(r"\\(.)", lambda m: escapes.get(m[1], m[0]), double, flags=re.DOTALL)
        elif name:
            settings[name] = re.sub(r"[ \t]#.*", "", bare).strip(" \t")
    return settings
