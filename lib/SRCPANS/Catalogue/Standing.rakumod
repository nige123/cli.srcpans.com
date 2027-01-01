# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT honest-evidence.srcpans.com lives here in code: what may be said
# about a mix, given what was checked, on what, and when.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Provider::Adapter;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Catalogue::Standing;

sub evidence-key(Str $recipe, Str $target, Str $provider --> Str) is export { "$recipe/$target/$provider" }

#| native, bridged, needs-recheck or none.  A mix counts as working only on
#| a recent, complete pass of this very recipe, provider and adapter.
sub standing-of(%recipe, %provider, Str $target, %evidence, DateTime $now --> Str) is export {
    return 'none' unless %provider;
    return 'none' unless %evidence;
    return 'needs-recheck' unless is-about-this-selection(%evidence, %recipe, %provider);
    return 'needs-recheck' unless is-a-complete-pass(%evidence);
    return 'needs-recheck' unless is-recent(%evidence, $now);
    %provider<language> eq $target ?? 'native' !! 'bridged';
}

sub is-about-this-selection(%evidence, %recipe, %provider --> Bool) {
    return False unless %evidence<release> eq %recipe<release>;
    return False unless %evidence<suite> eq %recipe<suite>;
    return False unless %evidence<provider_version> eq %provider<version>;
    return False unless (%evidence<artefact> // '') eq (%provider<artefact><sha256> // '');
    return False unless has-adapter(%provider<adapter>);          # the catalogue is newer than this srcpans
    %evidence<adapter> eq adapter-identity(%provider<adapter>);
}

sub is-a-complete-pass(%evidence --> Bool) is export {
    %evidence<outcome> eq 'pass' and %evidence<failed> == 0 and %evidence<omitted>.elems == 0;
}

sub is-recent(%evidence, DateTime $now --> Bool) {
    my $ran = DateTime.new(%evidence<ran_at>);
    $ran <= $now.later(:1day) and $ran >= $now.earlier(days => EVIDENCE-DAYS);
}

sub standing-in-words(Str $standing, Str $language --> Str) is export {
    given $standing {
        when 'native'        { 'Native' }
        when 'bridged'       { "Via %LANGUAGE-NAMES{$language}" }
        when 'needs-recheck' { 'Needs recheck' }
        default              { 'No mix yet' }
    }
}

sub reason-for(Str $standing, %evidence, DateTime $now --> Str) is export {
    given $standing {
        when 'native' | 'bridged' { phrase('catalogue.checks-passed-on', passed => %evidence<passed>, ran-at => %evidence<ran_at>.substr(0, 10)) }
        when 'none'               { phrase('catalogue.the-registry-has-no-tested') }
        default {
            return "a check failed: {%evidence<discrepancy> // 'see the evidence'}" if %evidence<outcome> eq 'fail';
            is-recent(%evidence, $now) ?? phrase('catalogue.what-was-checked') !! phrase('catalogue.last-checked-on', ran-at => %evidence<ran_at>.substr(0, 10));
        }
    }
}
