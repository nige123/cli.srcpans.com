# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: write-json-sorted, checksum-file
sub run(%request) { operation('checksum-file')(operation('write-json-sorted')(%request)) }
