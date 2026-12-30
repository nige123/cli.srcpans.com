# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: write-json-sorted, checksum-file
def run(request):
    return operation("checksum-file")(operation("write-json-sorted")(request))
