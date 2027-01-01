# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($bytes) {
    die 'INVALID_BYTES: give 16 bytes, as 32 hex digits' unless $bytes ~~ / ^ <[0..9 a..f A..F]> ** 32 $ /;
    my @bytes = $bytes.comb(2).map({ :16($_) });
    @bytes[6] = @bytes[6] +& 0x0f +| 0x40;    # version 4
    @bytes[8] = @bytes[8] +& 0x3f +| 0x80;    # the variant in the standard
    @bytes.fmt('%02x').words.rotor(4, 2, 2, 2, 6)».join.join('-')
}
