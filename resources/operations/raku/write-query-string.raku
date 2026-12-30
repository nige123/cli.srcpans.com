# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@pairs) { @pairs.map({ .map(&escaped).join('=') }).join('&') }

sub escaped(Str $part --> Str) {
    $part.subst(/ <-[A..Za..z0..9_.~-]> /, { .Str.encode('utf-8').list.fmt('%%%02X', '') }, :g);
}
