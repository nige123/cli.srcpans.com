# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) {
    my (%file, $section);
    for my $line (split /\n/, $text) {
        next if $line =~ /^\s*([;#].*)?$/;
        if ($line =~ /^\[([^\]]+)\]\s*$/) { $section = $file{$1} //= {}; next }
        my ($name, $value) = $line =~ /^\s*([^=]+?)\s*=\s*(.*?)\s*$/;
        die "INVALID_INI: a line is neither a section nor a setting\n" if not $section or not defined $name;
        $section->{$name} = $value;
    }
    return \%file;
};
