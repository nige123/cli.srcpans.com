# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($value, $path) {
    my $here = $value;
    for my $step (split m{/}, $path) {
        my $kind = ref $here;
        my $has  = $kind eq 'HASH' ? exists $here->{$step} : $kind eq 'ARRAY' && $step =~ /^\d+$/ && $step < @$here;
        die "NOT_FOUND: there is no $step here\n" unless $has;
        $here = $kind eq 'HASH' ? $here->{$step} : $here->[$step];
    }
    return $here;
};
