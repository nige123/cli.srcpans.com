# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($value, $path) {
    my $here = $value;
    $here = step-into($here, $_) for $path.split('/');
    $here;
}

sub step-into($here, Str $step) {
    return $here{$step}     if $here ~~ Associative and $here{$step}:exists;
    return $here[$step.Int] if $here ~~ Positional and $step ~~ /^ \d+ $/ and $step < $here.elems;
    die "NOT_FOUND: there is no $step here";
}
