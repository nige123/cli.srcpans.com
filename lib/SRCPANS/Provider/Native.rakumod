# Copyright Nige Ltd. Author: Nigel Hamilton.
# The operations Raku itself, or a Raku distribution, already does well.
# A distribution is loaded only when its operation is bound: srcpans itself
# needs none of them.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Provider::Native;

my constant END-OF-DATA = 2012;            # how Text::CSV says it read everything

sub batch-natively(@items, Int $size) is export {
    @items.batch($size).map(*.Array).Array;
}

#| The mistake worth keeping: without :partial, .rotor drops a short last
#| group.  Only the test profile may choose it.
sub rotor-by-default(@items, Int $size) is export {
    @items.rotor($size).map(*.Array).Array;
}

sub read-csv(Str $text) is export {
    my $csv     = needed-distribution('Text::CSV').new(:binary, :!auto-diag);
    my $lines   = lines-of-text($text);
    my @records = gather while $csv.getline($lines) -> $record { take $record.list.map(~*).Array };

    my $diagnosis = $csv.error_diag;
    return @records if $csv.eof and $diagnosis[0] == END-OF-DATA;
    stop-with('INVALID_CSV', phrase('provider.the-text-is-not-well', why => $diagnosis[1]));
}

#| Text::CSV reads handles, so the text goes through one that reads memory.
sub lines-of-text(Str $text) {
    my $bytes = $text.encode;
    my $at    = 0;
    my class InMemory is IO::Handle {
        method READ(Int $count) { LEAVE { $at += $count }; $bytes.subbuf($at min $bytes.elems, $count) }
        method EOF()            { $at >= $bytes.elems }
        method WRITE(|)         { False }
        submethod TWEAK()       { self.encoding('utf8'); self.chomp = False }
    }
    InMemory.new;
}

sub render-cro-template(Str $template, %view --> Str) is export {
    stop-with('INVALID_TEMPLATE', phrase('provider.a-template-is-named-never'))
        unless $template ~~ / ^ <[a..z 0..9 -]>+ [ '/' <[a..z 0..9 -]>+ ]? $ /;
    exported-by('Cro::WebApp::Template', '&render-template')("$template.crotmp", %view).Str;
}

#| The distribution's own type, loaded the first time it is needed.
sub needed-distribution(Str $name) {
    my $loaded = try (require ::($name));
    return $loaded unless $!;
    stop-with('RUNTIME_MISSING', phrase('provider.this-operation-needs-the-raku', :$name), distribution => $name);
}

#| One routine a module exports.  Not every module has a package of its own
#| name to look in, so this asks the loaded unit itself.
sub exported-by(Str $module, Str $routine) {
    my $unit = try $*REPO.need(CompUnit::DependencySpecification.new(short-name => $module));
    stop-with('RUNTIME_MISSING', phrase('provider.this-operation-needs-the-raku-distribution', :$module), distribution => $module) without $unit;
    $unit.handle.export-package<DEFAULT>.WHO{$routine};
}
