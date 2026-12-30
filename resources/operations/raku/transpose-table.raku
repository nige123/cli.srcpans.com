# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@rows) {
    die 'UNEVEN_ROWS: the rows are not all one length' if @rows.map(*.elems).unique > 1;
    return [] unless @rows;
    (^@rows[0]).map(-> $column { @rows.map(*[$column]).Array }).Array;
}
