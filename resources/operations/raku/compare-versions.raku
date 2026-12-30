# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($first, $second) { (parts-of($first) cmp parts-of($second)).Int }

#| A release comes after everything that led up to it, and words after numbers.
sub parts-of(Str $version --> List) {
    my ($release, $before) = $version.split('-', 2);
    my @led-up = ($before // '').split('.', :skip-empty).map({ / ^ \d+ $ / ?? (0, .Int, '') !! (1, 0, $_) });
    ($release.split('.').map(*.Int).List, $before.defined ?? 0 !! 1, @led-up.List);
}
