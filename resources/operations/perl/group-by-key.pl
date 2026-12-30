# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($records, $field) {
    my %groups;
    for my $record (@$records) {
        die "NO_SUCH_FIELD: a record has no $field\n" unless exists $record->{$field};
        push @{ $groups{ $record->{$field} } }, $record;
    }
    return \%groups;
};
