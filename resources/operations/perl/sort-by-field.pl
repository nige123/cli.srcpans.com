# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($records, $field) {
    die "NO_SUCH_FIELD: a record has no $field\n" if grep { !exists $_->{$field} } @$records;
    return [sort { $a->{$field} cmp $b->{$field} } @$records];
};
