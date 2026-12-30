# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(state, moves, map):
    for move in moves:
        if move not in map.get(state, {}):
            raise ValueError(f"NO_SUCH_MOVE: {state} cannot {move}")
        state = map[state][move]
    return state
