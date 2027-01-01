# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(words, flags, valued):
    words, options, rest = list(words), [], []
    while words:
        word = words.pop(0)
        if word == "--":
            return {"options": options, "words": rest + words}
        if word == "-" or not word.startswith("-"):
            rest.append(word)
            continue
        if word.startswith("--"):
            name, equals, value = word[2:].partition("=")
            known = len(name) > 1
        else:
            name, value, equals, known = word[1], word[2:], "", True
        if known and name in valued:
            if not equals and not value:
                if not words:
                    raise ValueError(f"MISSING_VALUE: {name} needs a value")
                value = words.pop(0)
            options.append([name, value])
        elif known and name in flags:
            if equals:
                raise ValueError(f"UNEXPECTED_VALUE: {name} takes no value")
            options.append([name, True])
            if value:
                words.insert(0, "-" + value)
        else:
            raise ValueError(f"UNKNOWN_OPTION: there is no option {name}")
    return {"options": options, "words": rest}
