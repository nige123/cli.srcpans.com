# Copyright Nige Ltd. Author: Nigel Hamilton.
# What a pack would tell somebody, said before anybody sends it.  A statement
# about a project stays with the project.  One about software may leave only
# where the software's own terms allow passing it on.
use v6.d;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Proof::Disclosure;

my constant ABOUT-A-PROJECT = <reliance withdrawal>;

sub what-would-leave($book --> List) is export {
    $book.statements.map({ told-by($book, $_) }).List;
}

sub told-by($book, %statement --> Hash) {
    my $stays = why-it-stays($book, %statement);
    %(
        kind  => %statement<kind>, sha256 => %statement<sha256>, signer => %statement<signer>, stays => $stays.defined,
        names => names-in(%statement<predicate>).Array, |(why => $stays with $stays),
    );
}

sub why-it-stays($book, %statement) {
    my $claim = %statement<kind> eq 'verification' ?? $book.claim(%statement<predicate><claim_sha256>) !! %statement;
    return phrase('proof.stays-private') if not $claim.defined or $claim<kind> eq any(ABOUT-A-PROJECT);
    return Nil if $claim<kind> eq 'promise';
    my $record = $book.pack.document($claim<subject>);
    return phrase('proof.stays-unknown')  without $record;
    my $rights = rights-behind($book, $claim);
    return phrase('proof.stays-own-code') if $claim<kind> eq 'implementation' and $record<source>;
    return phrase('proof.stays-rights')   unless ($rights<actions><redistribute> // 'unknown') eq 'allowed';
    Nil;
}

#| What may be done with the software, from the release that names it.
sub rights-behind($book, %claim --> Hash) {
    my $release = %claim<kind> eq 'release' ?? %claim<subject> !! %claim<predicate><release_sha256>;
    my $record  = $release.defined ?? $book.pack.document($release) !! Nil;
    my $rights  = $record.defined ?? $book.pack.document($record<rights_sha256>) !! Nil;
    $rights // {};
}

#| Every name a reader of the statement would learn.
sub names-in(%predicate --> List) {
    my @plain = %predicate<software consumer recipe run_id>.grep(*.defined);
    my @refs  = (|%predicate<promise local_promise required_promise>, |(%predicate<promises> // []).list).grep(*.defined).map(*<invariant_id>);
    (|@plain, |@refs).unique.sort.List;
}
