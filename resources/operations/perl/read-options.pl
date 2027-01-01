# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($words, $flags, $valued) {
    my @words = @$words;
    my (@options, @rest);
    while (@words) {
        my $word = shift @words;
        return { options => \@options, words => [@rest, @words] } if $word eq '--';
        if ($word eq '-' or $word !~ /\A-/) { push @rest, $word; next }

        my ($name, $equals, $value) = $word =~ /\A--([^=]*)(=?)(.*)\z/s;
        my $is_known = length($name // '') > 1;
        ($name, $equals, $value, $is_known) = (substr($word, 1, 1), '', substr($word, 2), 1) if $word !~ /\A--/;
        if ($is_known and grep { $_ eq $name } @$valued) {
            die "MISSING_VALUE: $name needs a value\n" unless $equals or length $value or @words;
            $value = shift @words unless $equals or length $value;
            push @options, [$name, $value];
        }
        elsif ($is_known and grep { $_ eq $name } @$flags) {
            die "UNEXPECTED_VALUE: $name takes no value\n" if $equals;
            push @options, [$name, JSON::PP::true];
            unshift @words, "-$value" if length $value;
        }
        else { die "UNKNOWN_OPTION: there is no option $name\n" }
    }
    return { options => \@options, words => \@rest };
};
