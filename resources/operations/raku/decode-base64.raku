# Copyright Nige Ltd. Author: Nigel Hamilton.
my constant PLACES = %( |( |('A' .. 'Z'), |('a' .. 'z'), |('0' .. '9'), '+', '/' ).antipairs );

sub run($text) {
    die 'INVALID_BASE64: that is not Base64' unless is-base64($text);
    my @bytes = $text.comb(4).map({ |three-bytes($_) });
    Blob.new(@bytes).decode('utf-8');
}

sub is-base64(Str $text --> Bool) {
    return False unless $text.chars %% 4;
    so $text ~~ / ^ <[A..Za..z0..9+/]>* '=' ** 0..2 $ /;
}

sub three-bytes(Str $four --> List) {
    my $padding = $four.comb('=').elems;
    my $bits    = [+] $four.comb.map({ PLACES{$_} // 0 }) Z* 262144, 4096, 64, 1;
    (16, 8, 0).map({ $bits +> $_ +& 255 }).head(3 - $padding).List;
}
