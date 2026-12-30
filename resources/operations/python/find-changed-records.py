# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: difference-of-lists, compare-json
def run(before, after, key):
    old = {record[key]: record for record in before}
    new = {record[key]: record for record in after}
    removed, added = operation("difference-of-lists")(sorted(old), sorted(new))
    changed = [name for name in sorted(new) if name in old and operation("compare-json")(old[name], new[name])]
    return {"added": added, "removed": removed, "changed": changed}
