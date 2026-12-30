# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    my $bytes = $text.encode('utf-8').decode('latin-1');
    $bytes.subst(/ '%' (<xdigit> ** 2) /, { :16(~$0).chr }, :g).encode('latin-1').decode('utf-8');
}
