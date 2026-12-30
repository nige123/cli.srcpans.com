# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: group-by-key, add-decimals
sub run(@records, $by, $amount) {
    my %groups = operation('group-by-key')(@records, $by);
    %groups.map({ .key => operation('add-decimals')(.value.map(*.{$amount}).Array) }).Hash;
}
