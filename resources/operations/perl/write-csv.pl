# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($rows) {
    return join '', map { join(',', map { quoted($_) } @$_) . "\n" } @$rows;
};

sub quoted ($field) {
    return $field unless $field =~ /[,"\n\r]/;
    return '"' . $field =~ s/"/""/gr . '"';
}
