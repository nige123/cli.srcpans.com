# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($names, $pattern) {
    my %shape = ('*' => '.*', '?' => '.');
    my $shape = join '', map { $shape{$_} // quotemeta } split //, $pattern;
    return [grep { /\A$shape\z/s } @$names];
};
