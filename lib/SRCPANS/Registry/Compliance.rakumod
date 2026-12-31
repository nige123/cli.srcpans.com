# Copyright Nige Ltd. Author: Nigel Hamilton.
# Whether what a project uses is what its organisation approved.  A registry
# that was not reached has said nothing, and nothing is never a yes.
use v6.d;
use SRCPANS::Registry::Papers;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Registry::Compliance;

#| Each piece of news that is not known to pass this project by, with the
#| operation it touches.
sub news-of(%uses, @news, @releases --> List) is export {
    my %names = names-by-release(%uses, @releases);
    @news.map(-> %piece { |%piece<releases>.map(-> %release { about-ours(%piece<news>, %release, %names) }) }).grep(*.defined).List;
}

#| The operations here that run each release: two may share one.
sub names-by-release(%uses, @releases --> Hash) is export {
    my %names;
    for %uses.sort(*.key) -> $use {
        my $release = release-in-use($use.value, @releases) or next;
        %names{$release<digest>}.push($use.key);
    }
    %names;
}

sub about-ours(%news, %release, %names) {
    return Nil unless %names{%release<digest>}:exists;
    return Nil if %release<assessment> eq 'NOT_AFFECTED';
    %( names => %names{%release<digest>}, |(<event summary>.map({ $_ => %news{$_}.subst(/ <:C> /, ' ', :g) })), url => %news<url>, fixed_in => %news<fixed_in>, |(%release<assessment why>:p) );
}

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
