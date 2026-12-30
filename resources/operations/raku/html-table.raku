# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: escape-html
sub run(@rows) {
    my &escaped = operation('escape-html');
    my @lines   = @rows.map({ '<tr>' ~ .map({ "<td>{escaped($_)}</td>" }).join ~ '</tr>' });
    "<table>{@lines.join}</table>";
}
