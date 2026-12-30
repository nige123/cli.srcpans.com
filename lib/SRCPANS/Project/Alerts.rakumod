# Copyright Nige Ltd. Author: Nigel Hamilton.
# What has happened to the original software since this project took it in.
# The whole public list comes here and is compared on this machine, so
# nobody else learns what the project uses.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Settings;

unit module SRCPANS::Project::Alerts;

#| Refuse anything else before reading it: an odd document must never look
#| like good news.  contracts/v1/alerts.schema.json has the whole shape.
sub must-be-an-alert-list(%list) is export {
    return if (%list<schema> // '') eq 'srcpans.alerts/1' and all(%list<watched alerts>.map({ $_ ~~ Positional }));
    stop-with('INVALID_DOCUMENT', 'What the site sent is not a list of alerts, so nothing is known about what you use.');
}

#| How each operation in use stands against the public list.
sub standing-against(%lock, %list, DateTime :$now = DateTime.now --> List) is export {
    my %watched = %list<watched>.map({ .<package> => $_ });
    my %alerts  = %list<alerts>.classify(*<package>);
    %lock<bindings>.sort(*.key).map({ operation-standing(.key, .value, %watched, %alerts, $now) }).List;
}

sub operation-standing(Str $name, %binding, %watched, %alerts, DateTime $now --> Hash) {
    my %original = original-of(%binding);
    my @alerts   = (%alerts{%original<package> // ''} // []).map(&in-plain-text);
    %( :$name, is-ours => %binding<provider><kind> eq 'local', title => %original<title> // 'your own code', version => %original<version> // '',
       alerts => @alerts.Array, standing => standing-of(@alerts, %watched{%original<package> // ''}, $now) );
}

#| The package itself, or the one that code brought home took the place of.
sub original-of(%binding --> Hash) is export {
    return %binding<provider> unless %binding<provider><kind> eq 'local';
    %binding<replaced> // {};
}

#| The gravest thing known.  Not knowing is never the same as all clear.
sub standing-of(@alerts, $watched, DateTime $now --> Str) {
    my $gravest = <flaw withdrawn new-version>.first({ $_ eq any(@alerts.map(*<kind>)) }) // '';
    return $gravest if $gravest eq 'flaw' | 'withdrawn';
    return 'not-watched' unless $watched;
    return 'not-watched' unless $watched<watches>.elems;
    return 'not-checked' unless is-recent($watched<checked_at>, $now);
    return $gravest if $gravest;
    'flaws' eq any($watched<watches>.list) ?? 'clear' !! 'versions-only';
}

sub is-recent($checked-at, DateTime $now --> Bool) {
    return False unless $checked-at;
    $now - DateTime.new($checked-at) < ALERT-DAYS * 86_400;
}

#| Other people's words, with nothing in them a terminal would act on.
sub in-plain-text(%alert --> Hash) {
    %alert.map({ .key => .value.Str.subst(/ <:C> /, ' ', :g) }).hash;
}
