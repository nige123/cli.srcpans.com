# Copyright Nige Ltd. Author: Nigel Hamilton.
# Whether what a project uses is what its organisation approved.  A registry
# that was not reached has said nothing, and nothing is never a yes.
use v6.d;
use SRCPANS::Registry::Papers;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Registry::Compliance;

#| One line for each operation: { name, recipe, outcome, why, release }.
sub compliance(%uses, @releases, &drift-of --> List) is export {
    %uses.sort(*.key).map({ judged-one(.key, .value, release-in-use(.value, @releases), drift-of(.key, .value)) }).List;
}

sub judged-one(Str $name, %binding, $release, @drift --> Hash) {
    my ($outcome, $why) = outcome-of($release, @drift);
    %( :$name, recipe => "%binding<recipe>\@%binding<release>", :$outcome, :$why, release => ($release ?? $release<digest> !! Nil) );
}

sub outcome-of($release, @drift --> List) {
    return ('REVIEW', @drift.join('; '))                                      if @drift;
    return ('REVIEW', phrase('registry.nobody-proposed-it'))                  without $release;
    given $release<standing> {
        when 'approved'   { ('MET', phrase('registry.approved')) }
        when 'deprecated' { ('MET', phrase('registry.deprecated')) }
        when 'revoked'    { ('DENIED', phrase('registry.revoked')) }
        when 'held'       { ('DENIED', phrase('registry.held', why => $release<verdict><reasons>.map(*<why>).join(' '))) }
        default           { ('REVIEW', phrase('registry.waiting', standing => $_)) }
    }
}

#| The worst of them, as a code for a build to stop on.
sub worst-of(@judged --> Str) is export {
    return 'POLICY_DENIED'          if @judged.first(*<outcome> eq 'DENIED');
    return 'POLICY_REVIEW_REQUIRED' if @judged.first(*<outcome> eq 'REVIEW');
    'POLICY_MET';
}
