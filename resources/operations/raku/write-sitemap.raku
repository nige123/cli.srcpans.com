# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: escape-html
sub run(@addresses) {
    my @lines = @addresses.map({ "<url><loc>{operation('escape-html')($_)}</loc></url>" });
    ('<?xml version="1.0" encoding="UTF-8"?>', '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">', |@lines, '</urlset>').map(* ~ "\n").join;
}
