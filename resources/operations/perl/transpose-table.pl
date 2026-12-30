# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($rows) {
    return [] unless @$rows;
    my $width = @{ $rows->[0] };
    die "UNEVEN_ROWS: the rows are not all one length\n" if grep { @$_ != $width } @$rows;
    return [map { my $column = $_; [map { $_->[$column] } @$rows] } 0 .. $width - 1];
};
