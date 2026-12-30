# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($title) {
    my $plain = $title.NFD.grep({ .uniprop ne 'Mn' }).map(*.chr).join.lc;
    $plain.comb(/ <[a..z0..9]>+ /).join('-');
}
