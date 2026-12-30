# Copyright Nige Ltd. Author: Nigel Hamilton.
from graphlib import CycleError, TopologicalSorter


def run(needs):
    work, order = TopologicalSorter(needs), []
    try:
        work.prepare()
    except CycleError:
        raise ValueError("CIRCLE: each of these waits for another")
    while work.is_active():
        ready = sorted(work.get_ready())
        order += ready
        work.done(*ready)
    return order
