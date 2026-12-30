# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@rows) {
    @rows.map({ .map(&quoted).join(',') ~ "\n" }).join;
}

sub quoted(Str $field --> Str) {
    return $field unless $field ~~ / <[,"\n\r]> /;
    '"' ~ $field.subst('"', '""', :g) ~ '"';
}
