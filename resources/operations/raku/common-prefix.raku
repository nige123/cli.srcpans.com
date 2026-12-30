# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@names) {
    return '' unless @names;
    my ($first, $last) = @names.min, @names.max;
    my $same = (^min($first.chars, $last.chars)).first({ $first.substr($_, 1) ne $last.substr($_, 1) });
    $first.substr(0, $same // min($first.chars, $last.chars));
}
