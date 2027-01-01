# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@given, @flags, @valued) {
    my @words = @given;
    my (@options, @rest);
    while @words {
        my $word = @words.shift;
        return %( :@options, words => [|@rest, |@words] ) if $word eq '--';
        if $word eq '-' or not $word.starts-with('-') { @rest.push($word); next }

        my $is-long  = $word.starts-with('--');
        my $equals   = $is-long && $word.contains('=');
        my $name     = $is-long ?? $word.substr(2).split('=', 2)[0] !! $word.substr(1, 1);
        my $value    = $is-long ?? ($equals ?? $word.split('=', 2)[1] !! '') !! $word.substr(2);
        my $is-known = not $is-long && $name.chars < 2;
        if $is-known and $name eq any(@valued) {
            die "MISSING_VALUE: $name needs a value" unless $equals or $value.chars or @words;
            $value = @words.shift unless $equals or $value.chars;
            @options.push([$name, $value]);
        }
        elsif $is-known and $name eq any(@flags) {
            die "UNEXPECTED_VALUE: $name takes no value" if $equals;
            @options.push([$name, True]);
            @words.unshift("-$value") if $value.chars;
        }
        else { die "UNKNOWN_OPTION: there is no option $name" }
    }
    %( :@options, words => @rest )
}
