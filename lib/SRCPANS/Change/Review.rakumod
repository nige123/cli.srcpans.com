# Copyright Nige Ltd. Author: Nigel Hamilton.
# The exact change a person is asked to accept, with an ID that means it and
# nothing else.  Alter any part of it and the ID is another.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Change::Prepare;

unit module SRCPANS::Change::Review;

sub review-candidate($project, Str $name --> Hash) is export {
    my ($work, $candidate) = current-candidate($project, $name);
    my $evidence = $work.kept('evidence');
    without $evidence { stop-with('UNASSESSED', "Nothing has tested this candidate for $name yet. Run: srcpans test $name") }
    stop-with('UNASSESSED', "The candidate changed after it was tested. Run: srcpans test $name") if $evidence<candidate> ne digest-of($candidate);

    my %change = change-from($candidate, $evidence, $work.patch);
    if $evidence<outcome> eq 'pass' {
        write-json(private-folder('changes').add("%change<id>.json"), { change => %change, candidate => $candidate, evidence => $evidence, project => $project.key, folder => $work.folder.Str });
    }
    %change;
}

sub change-from($candidate, $evidence, Str $patch --> Hash) {
    my %change =
        schema => 'srcpans.change/1', binding => $candidate<binding>, previous => $candidate<previous>, proposed => $candidate<proposed>,
        base => $candidate<base>, files => $candidate<files>, evidence => digest-of($evidence), patch => digest-of-text($patch);
    %( |%change, id => digest-of(%change), patch_text => $patch, outcome => $evidence<outcome>, checks => $evidence<checks> );
}

#| A reviewed change by its ID, or by enough of it to be the only one.
sub kept-change($project, Str $id --> Hash) is export {
    stop-with('INVALID_ARGUMENT', 'A change ID is letters a to f and digits, at least 8 of them.') unless $id ~~ / ^ <[0..9 a..f]> ** 8..64 $ /;
    my @found = private-folder('changes').dir(test => { .starts-with($id) and .ends-with('.json') }).map({ read-json-file($_) }).grep(*<project> eq $project.key);
    stop-with('UNKNOWN_CHANGE', "There is no reviewed change $id for this project.") unless @found;
    stop-with('INVALID_ARGUMENT', "More than one change starts with $id. Give more of it.") if @found > 1;
    @found[0];
}

#| Is this still the change that was reviewed, part for part?
sub is-unaltered(%kept --> Bool) is export {
    my %change    = %kept<change>;
    my %candidate = %kept<candidate>;
    my %said = <schema binding previous proposed base files evidence patch>.map({ $_ => %change{$_} });
    return False if digest-of(%said) ne %change<id>;
    return False if digest-of(%kept<evidence>) ne %change<evidence>;
    return False if digest-of(%candidate) ne %kept<evidence><candidate>;
    return False if canonical(%candidate<proposed>) ne canonical(%change<proposed>);
    not %change<files>.pairs.first({ digest-of-text(%candidate<contents>{.key} // '') ne .value }).defined;
}
