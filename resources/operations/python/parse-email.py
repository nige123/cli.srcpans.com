# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(message):
    import re
    from email.parser import HeaderParser
    head, _, body = message.replace("\r\n", "\n").partition("\n\n")
    head = head.removesuffix("\n")
    for line in re.sub(r"\n[ \t]+", " ", head).split("\n"):
        if "\r" in line or not re.match(r"[!-9;-~]+:", line):
            raise ValueError("INVALID_MESSAGE: the message does not begin with well formed headers")
    read = HeaderParser().parsestr(head + "\n\n")
    headers = [[name, re.sub(r"\n[ \t]+", " ", value).strip(" \t")] for name, value in read.items()]
    return {"headers": headers, "body": body}
