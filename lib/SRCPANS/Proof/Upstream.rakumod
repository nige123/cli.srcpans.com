# Copyright Nige Ltd. Author: Nigel Hamilton.
# Something happened to software upstream: what of ours was made from it?
# It looks at what runs, at what is prepared, and at code of our own that
# took the software's place, because a copy does not forget where it is from.
# What it finds is a reason to look, never leave to change anything.
#
#     { "schema": "srcpans.upstream-event/1", "id": "…", "happened": "flaw",
#       "package": "pkg:pypi/more-itertools", "versions": ["11.2.1"],
#       "symbols": ["chunked"], "url": "https://…", "source": "read" }
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Change::Workspace;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Proof::Upstream;

my constant HAPPENED = <flaw withdrawn new-version source-change licence-change>;
my constant FIELDS   = <schema id happened package versions symbols url source>;

sub read-event(IO() $file --> Hash) is export {
    my $said  = read-json-file($file);
    my $whole = ($said ~~ Associative and ($said<schema> // '') eq 'srcpans.upstream-event/1' and not $said.keys.first({ $_ eq none(FIELDS) }));
    stop-with('INVALID_DOCUMENT', phrase('proof.not-an-event')) unless $whole and $said<id> and $said<package> and $said<happened> eq any(HAPPENED);
    $said;
}

#| Whether the news itself was read.  Silence from a source is not good news.
sub was-read(%event --> Bool) is export { (%event<source> // '') eq 'read' }

#| Everything in this project that came from the package, however it came.
sub made-from($project, %event --> List) is export {
    my %lock = $project.lock;
    my @used = %lock<bindings>.sort(*.key).map({ |ways-it-came(.key, .value, 'installed', %event) });
    my @next = %lock<bindings>.keys.sort.map({
        my $candidate = SRCPANS::Change::Workspace.for-operation($project, $_).kept('candidate');
        my $is-new    = ($candidate.defined and canonical($candidate<proposed>) ne canonical(%lock<bindings>{$_}));
        $is-new ?? |ways-it-came($_, $candidate<proposed>, 'candidate', %event) !! Empty;
    });
    (|@used, |@next).map({ %( |$_, tests => $project.tests-naming(.<promise>).Array ) }).List;
}

sub ways-it-came(Str $name, %binding, Str $state, %event --> List) {
    my %provider = %binding<provider>;
    my &found    = -> Str $relation, $version { %(
        operation => $name, :$state, :$relation, promise => %binding<promise><consumer>, :$version,
        |(file => $_ with %provider<file>), relevance => relevance($relation, $version, %event),
    ) };
    return (found('runs', %provider<version>),)               if is-of(%provider<package>, %event);
    return (found('translated', %provider<origin><commit>),)  if %provider<origin> and is-from(%provider<origin><repository>, %event);
    return (found('took-its-place', %binding<replaced><version>),) if %binding<replaced> and is-of(%binding<replaced><package>, %event);
    ();
}

#| 'pkg:pypi/more-itertools@11.2.1' is a version of 'pkg:pypi/more-itertools'.
sub is-of($package, %event --> Bool) { ($package // '').split('@')[0].lc eq %event<package>.split('@')[0].lc }
sub is-from($repository, %event --> Bool) { so $repository and ($repository // '').lc.subst(/ '.git' $ /, '') eq %event<package>.lc.subst(/ '.git' $ /, '') }

#| Known only where the very version runs here.  Our own code in its place may
#| share the fault or not, and only somebody who looks can say.
sub relevance(Str $relation, $version, %event --> Str) {
    my @versions = (%event<versions> // []).list;
    return 'possible' if $relation ne 'runs' or not @versions;
    ($version // '') eq any(@versions) ?? 'known' !! 'not-this-version';
}

#| Other projects whose signed evidence says they run it.
sub others-made-from($book, %event, Str $ours --> List) is export {
    my @uses = $book.statements.grep({ .<kind> eq 'reliance' and .<predicate><consumer> ne $ours });
    @uses.map(-> %use {
        my $record = $book.pack.document(%use<predicate><provider_sha256>);
        $record.defined && is-of($record<package>, %event)
            ?? %( consumer => %use<predicate><consumer>, promise => %use<predicate><local_promise><invariant_id>, standing => $book.consumer(%use)<standing>, relevance => relevance('runs', $record<version>, %event) )
            !! Empty;
    }).unique(:as(*.<consumer>)).List;
}
