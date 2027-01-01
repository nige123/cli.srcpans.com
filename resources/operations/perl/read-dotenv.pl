# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) {
    my $setting = qr/(?:export[ \t]+)?([A-Za-z_][A-Za-z0-9_]*)[ \t]*=/;
    my $quoted  = qr/[ \t]*(?:'([^']*)'|"((?:[^"\\]|\\.)*)")[ \t]*(?:\#[^\n]*)?/s;
    my $plain   = qr/(?![ \t]*['"])([^\n]*)/;
    my %escapes = (n => "\n", r => "\r", t => "\t", '"' => '"', '\\' => '\\');

    $text = $text =~ s/\A\x{FEFF}//r =~ s/\r+\n/\n/gr;
    my %settings;
    pos($text) = 0;
    while (pos($text) < length $text) {
        my $at = pos $text;
        $text =~ /\G[ \t]*(?:$setting(?:$quoted|$plain)|\#[^\n]*)?(?:\n|\z)/gc
            or die 'INVALID_SETTINGS: line ' . (1 + (substr($text, 0, $at) =~ tr/\n//)) . " cannot be read\n";
        my ($name, $single, $double, $bare) = ($1, $2, $3, $4);
        next unless defined $name;
        $settings{$name} = $single // (defined $double
            ? $double =~ s/\\(.)/$escapes{$1} \/\/ "\\$1"/gser
            : $bare =~ s/[ \t]#.*//r =~ s/\A[ \t]+|[ \t]+\z//gr);
    }
    return \%settings;
};
