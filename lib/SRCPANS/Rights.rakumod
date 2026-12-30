# Copyright Nige Ltd. Author: Nigel Hamilton.
# Respect for the people whose work is reused.  Only software under a
# permissive licence can be an ingredient, and each use of it needs its own
# recorded permission: running a package is not leave to rewrite it.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Rights;

#| The licences an ingredient may carry, by SPDX name.  Each lets anyone use,
#| change and pass on the work, asking for credit and its notices and
#| nothing about the rest of their software.  Adding one is a person's call.
constant PERMISSIVE is export = set <
    0BSD Apache-2.0 Artistic-1.0-Perl Artistic-2.0 BSD-2-Clause BSD-3-Clause
    BSL-1.0 ISC MIT MIT-0 PSF-2.0 Python-2.0 Unlicense Zlib
>;

constant ACTIONS is export = <fetch install run inspect send-to-model adapt bundle redistribute>;

#| The permissive licence a person would be using this under, or nothing.
#| A choice (OR) needs one permissive arm; a combination (AND) needs all.
#| Anything not understood is not permissive.
sub permissive-choice(Str $expression --> Str) is export {
    my $plain = $expression.subst(/<[()]>/, '', :g).trim;
    return Str if $expression.contains('(') and $plain.contains(' AND ') and $plain.contains(' OR ');

    for $plain.split(/ \s+ OR \s+ /) -> $arm {
        return $arm if all($arm.split(/ \s+ AND \s+ /).map(*.trim)) ∈ PERMISSIVE;
    }
    Str;
}

#| What is wrong with a provider's licences, its own and those it brings
#| with it.  Empty means every one of them is permissive.
sub licence-faults(%provider --> List) is export {
    my @all = { name => %provider<package>, licence => %provider<rights><licence> }, |(%provider<dependencies> // []).list;
    @all.grep({ not permissive-choice(.<licence> // '').defined })
        .map({ phrase('checks.is-under-which', name => .<name>, licence => (.<licence> || 'no known licence')) }).List;
}

sub check-permissive(%provider) is export {
    my @faults = licence-faults(%provider);
    return unless @faults;
    stop-with(
        'RIGHTS_UNCLEARED',
        phrase('checks.only-permissively-licensed-software-can', fault => @faults[0]),
        action  => 'use',
        licence => %provider<rights><licence>,
    );
}

#| May this be done with this package, here?  A project may refuse more
#| than the licence does; it can never allow more.
sub may(Str $action, %rights, %policy --> Bool) is export {
    return False if $action eq any((%policy<refuse> // []).list);
    (%rights<actions>{$action} // 'unknown') eq 'allowed';
}

sub check-permission(Str $action, %provider, %policy = {}) is export {
    return if may($action, %provider<rights>, %policy);
    my $recorded = %provider<rights><actions>{$action} // 'unknown';
    my $why = $recorded eq 'allowed' ?? phrase('checks.this-project-refuses-it') !! phrase('checks.the-recorded-permission-is', :$recorded);
    stop-with('RIGHTS_UNCLEARED', phrase('checks.may-not-be-used', title => %provider<title>, :$action, :$why), :$action, provider => %provider<id>);
}

#| The credit and notices that travel with a provider's work.
sub notice-for(%provider --> Str) is export {
    qq:to/NOTICE/;
    {%provider<title>} ({%provider<package>})
    By {%provider<authors>.join(', ')}
    {%provider<source_url>}
    Licence: {%provider<rights><licence>}, {%provider<rights><licence_url>}

    {%provider<rights><notice>}
    NOTICE
}
