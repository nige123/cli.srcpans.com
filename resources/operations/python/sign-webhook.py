# Copyright Nige Ltd. Author: Nigel Hamilton.
import hashlib
import hmac


def run(secret, message):
    return hmac.new(secret.encode(), message.encode(), hashlib.sha256).hexdigest()
