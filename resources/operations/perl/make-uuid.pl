# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($bytes) {
    die "INVALID_BYTES: give 16 bytes, as 32 hex digits\n" unless $bytes =~ /\A[0-9a-fA-F]{32}\z/;
    my @bytes = unpack 'C16', pack 'H32', $bytes;
    $bytes[6] = $bytes[6] & 0x0f | 0x40;    # version 4
    $bytes[8] = $bytes[8] & 0x3f | 0x80;    # the variant in the standard
    return join '-', unpack 'H8 H4 H4 H4 H12', pack 'C16', @bytes;
};
