# Copyright Nige Ltd. Author: Nigel Hamilton.
# What a person would want to know before a plan is carried out: which
# promises are covered and by what, what is signed about the software and what
# is not, what would be added, who would be told, and the way back.  It only
# reads.
use v6.d;
use SRCPANS::Project;
use SRCPANS::Document;
use SRCPANS::Proof::Pack;
use SRCPANS::Proof::Release;
use SRCPANS::Signing::Published;
use SRCPANS::Signing::Publisher;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Proof::Outlook;

sub outlook-for($project, $catalogue, $book, %plan --> Hash) is export {
    my %recipe   = $catalogue.wanted-recipe(%plan<recipe>);
    my %provider = $catalogue.provider(%plan<selected><provider>);
    my $current  = $project.binding(%plan<binding>);
    my @covered  = promises-covered($project, %plan<promise>);
    %(
        promises     => @covered.Array,
        uncovered    => @covered.grep({ not .<covered> }).map(*<promise>).Array,
        evidence     => what-is-signed($book, %recipe, %provider),
        publisher    => who-published(%provider, $book.trust),
        dependencies => %( added => added-by(%provider).Array, removed => [] ),
        disclosure   => phrase('proof.tells-nobody'),
        rollback     => phrase($current ?? 'proof.back-to-before' !! 'proof.back-to-nothing', name => %plan<binding>),
        keep         => ($current ?? "{$current<provider><id>} {$current<provider><version>}" !! Nil),
    );
}

#| The project's promise is covered by its own tests and nothing else.  The
#| recipe's is its maker's to show.  Unless the two are word for word the
#| same, how they compare is for a person to say.
sub promises-covered($project, %promise --> List) {
    return (%( promise => %promise<publisher>, whose => 'the recipe’s', covered => True, by => [], why => phrase('proof.rests-on-recipe') ),) if rests-on-recipe(%promise);
    my $same  = %promise<consumer_digest> eq %promise<publisher_digest>;
    my @tests = $project.tests-naming(%promise<consumer>).map({ .IO.basename });
    (
        %( promise => %promise<consumer>, whose => 'yours', covered => so(@tests), by => @tests.Array ),
        %( promise => %promise<publisher>, whose => 'the recipe’s', covered => $same, by => [], why => phrase($same ?? 'proof.the-same-words' !! 'proof.nobody-compared') ),
    );
}

sub what-is-signed($book, %recipe, %provider --> Hash) {
    my %promise = published-promise(%recipe);
    my $record  = digest-of-text(record-bytes(provider-record(%provider)).decode);
    my @said    = $book.uses-of(%promise<invariant_id>, revision => %promise<revision>)<implementations>.grep(*<provider> eq $record);
    my $best    = @said.first(*<standing> eq 'evidenced') // @said[0];
    return %( standing => 'absent', why => phrase('proof.no-claim') ) without $best;
    %( |($best<standing why signer checked_at target>:p) );
}

sub who-published(%provider, $trust --> Hash) {
    return %( finding => 'absent', why => phrase('signing.no-publisher') ) unless %provider<artefact>;
    my %found = publisher-of-kept(%provider, :$trust);
    %( |(%found<finding why>:p) );
}

sub added-by(%provider --> List) {
    return () unless %provider<artefact>;
    (%provider<package>, |(%provider<dependencies> // []).map({ $_ ~~ Associative ?? .<package> // canonical($_) !! ~$_ })).List;
}
