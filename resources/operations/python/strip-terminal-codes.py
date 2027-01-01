# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(text):
    import re
    strings = r"\x1b[\]PX^_][^\x07\x1b]*(?:\x07|\x1b\\)"
    controls = r"(?:\x1b\[|\x9b)[0-?]*[ -/]*(?:[@-~]|\Z)"
    others = r"\x1b[ -/]*[0-~]"
    return re.sub(f"{strings}|{controls}|{others}", "", text)
