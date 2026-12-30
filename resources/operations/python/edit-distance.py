# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(start, end):
    row = list(range(len(end) + 1))
    for letter in start:
        following = [row[0] + 1]
        for place, other in enumerate(end):
            following.append(min(row[place + 1] + 1, following[place] + 1, row[place] + (letter != other)))
        row = following
    return row[-1]
