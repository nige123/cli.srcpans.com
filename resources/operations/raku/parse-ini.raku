# Copyright Nige Ltd. Author: Nigel Hamilton.
grammar INI {
    token TOP     { <skip>* <section>* }
    token section { '[' $<name>=<-[\]\n]>+ ']' \h* <end> [ <skip> | <setting> ]* }
    token setting { $<name>=<-[=\n\[;#]>+ '=' \h* $<value>=\N* <end> }
    token skip    { \h* [ <[;#]> \N* ]? \n }
    token end     { \n | $ }
}

sub run($text) {
    my $file = INI.parse($text) // die 'INVALID_INI: a line is neither a section nor a setting';
    $file<section>.map({ ~.<name> => settings-of($_) }).Hash;
}

sub settings-of($section) { $section<setting>.map({ .<name>.trim => .<value>.trim }).Hash }
