# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    $text.match(/ 'http' s? '://' <-[\s<>"()]>+ /, :g).map({ .Str.subst(/ <[.,;:!?]>+ $ /, '') }).Array;
}
