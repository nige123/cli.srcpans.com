# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    $text.split('&', :skip-empty).map({ [ (.split('=', 2).Slip, '').head(2).map(&unescaped) ] }).Array;
}

sub unescaped(Str $part --> Str) {
    my $bytes = $part.subst('+', ' ', :g).encode('utf-8').decode('latin-1');
    $bytes.subst(/ '%' (<xdigit> ** 2) /, { :16(~$0).chr }, :g).encode('latin-1').decode('utf-8');
}
