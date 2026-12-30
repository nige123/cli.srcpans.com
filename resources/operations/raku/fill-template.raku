# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($template, %values) {
    $template.subst(/ '{' (\w+) '}' /, { %values{~$0} // die "MISSING_VALUE: nothing was given for $0" }, :g);
}
