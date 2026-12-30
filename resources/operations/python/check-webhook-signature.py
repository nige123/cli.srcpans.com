# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: sign-webhook
from hmac import compare_digest


def run(secret, message, signature):
    return compare_digest(operation("sign-webhook")(secret, message).encode(), signature.encode())
