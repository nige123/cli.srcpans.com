# Copyright Nige Ltd. Author: Nigel Hamilton.
from ipaddress import ip_address, ip_network


def run(address, range):
    try:
        return ip_address(address) in ip_network(range)
    except ValueError as problem:
        raise ValueError(f"INVALID_ADDRESS: {problem}")
