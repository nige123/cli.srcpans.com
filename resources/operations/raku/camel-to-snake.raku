# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($name) {
    $name.subst(/ <?after <[a..z0..9]>> <?before <[A..Z]>> | <?after <[A..Z]>> <?before <[A..Z]> <[a..z]>> /, '_', :g).lc;
}
