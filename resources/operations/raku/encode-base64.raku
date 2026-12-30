# Copyright Nige Ltd. Author: Nigel Hamilton.
my constant LETTERS = [ |('A' .. 'Z'), |('a' .. 'z'), |('0' .. '9'), '+', '/' ];

sub run($text) { $text.encode('utf-8').list.rotor(3, :partial).map(&four-letters).join }

#| Three bytes are twenty-four bits, which are four letters.
sub four-letters(@bytes --> Str) {
    my $bits    = [+] (|@bytes, 0, 0).head(3) Z* 65536, 256, 1;
    my @letters = (18, 12, 6, 0).map({ LETTERS[$bits +> $_ +& 63] });
    @letters.head(@bytes + 1).join ~ '=' x (3 - @bytes);
}
