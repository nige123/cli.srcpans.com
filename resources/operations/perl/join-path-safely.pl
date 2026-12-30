# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($folder, $name) {
    die "OUTSIDE: that name leads out of the folder\n" if $name =~ m{^/|\0};
    my @place;
    for my $step (grep { $_ ne '' && $_ ne '.' } split m{/}, $name) {
        if ($step ne '..') { push @place, $step; next }
        die "OUTSIDE: that name leads out of the folder\n" unless @place;
        pop @place;
    }
    return join '/', $folder, @place;
};
