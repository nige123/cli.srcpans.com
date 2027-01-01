# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) {
    my regex ending  { \x07 || \x1b '\\' }
    my regex string  { \x1b <[\] P X ^ _]> <-[\x07 \x1b]>* <ending> }
    my regex control { [ \x1b '[' || \x9b ] <[\x30..\x3F]>* <[\x20..\x2F]>* [ <[\x40..\x7E]> || $ ] }
    my regex other   { \x1b <[\x20..\x2F]>* <[\x30..\x7E]> }
    $text.subst(/ <string> || <control> || <other> /, '', :g)
}
