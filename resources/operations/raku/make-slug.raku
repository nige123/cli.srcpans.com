# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($title) {
    # NFD splits é into e and its accent, so the accent can go and the e stay.
    my @letters = $title.NFD.grep({ not .uniprop.starts-with('M') });
    my $plain   = @letters.map(*.chr).join.lc;
    $plain.comb(/ <[a..z0..9]>+ /).join('-');
}
