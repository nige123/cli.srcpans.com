# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(value, path):
    here = value
    for step in path.split("/"):
        try:
            here = here[int(step)] if isinstance(here, list) else here[step]
        except (KeyError, IndexError, TypeError, ValueError):
            raise ValueError(f"NOT_FOUND: there is no {step} here")
    return here
