# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@records, $field) {
    die "NO_SUCH_FIELD: a record has no $field" if @records.first({ .{$field}:!exists });
    @records.classify(*.{$field}).Hash;
}
