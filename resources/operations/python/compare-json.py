# Copyright Nige Ltd. Author: Nigel Hamilton.
def names(value):
    return dict(value) if isinstance(value, dict) else {str(place): inner for place, inner in enumerate(value)}


def differences(before, after, path):
    if type(before) is not type(after) or not isinstance(before, (dict, list)):
        return [] if before == after else [["changed", path[1:]]]
    old, new, found = names(before), names(after), []
    for name in sorted(old.keys() | new.keys()):
        here = f"{path}.{name}"
        if name not in old:
            found.append(["added", here[1:]])
        elif name not in new:
            found.append(["removed", here[1:]])
        else:
            found += differences(old[name], new[name], here)
    return found


def run(before, after):
    return differences(before, after, "")
