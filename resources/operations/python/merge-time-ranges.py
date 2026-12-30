# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(ranges):
    whole = []
    for start, end in sorted(ranges):
        if whole and start <= whole[-1][1]:
            whole[-1][1] = max(whole[-1][1], end)
        else:
            whole.append([start, end])
    return whole
