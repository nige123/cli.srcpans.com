# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($lists) {
    my @made = ([]);
    for my $next (@$lists) {
        @made = map { my $so_far = $_; map { [@$so_far, $_] } @$next } @made;
    }
    return \@made;
};
