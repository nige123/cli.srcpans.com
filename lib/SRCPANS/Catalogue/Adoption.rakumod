# Copyright Nige Ltd. Author: Nigel Hamilton.
# Which recipes independent public projects really use.  Everything private,
# uncertain or out of date is dropped before anything is counted.
use v6.d;
use SRCPANS::Settings;

unit module SRCPANS::Catalogue::Adoption;

#| Recipes by how many different public projects have a current, passing
#| check of them, most first and then by name.  Zero is not on the board.
sub adoption-ranking(@records, DateTime :$now!, Str :$target --> List) is export {
    my @counted = @records.grep({ may-be-counted($_, $now) });
    @counted   .= grep(*<target> eq $target) with $target;
    my %projects = @counted.classify(*<recipe>, as => *<project>);
    %projects.map({ %( recipe => .key, projects => .value.unique.elems ) })
        .sort({ -.<projects>, .<recipe> }).List;
}

#| Public, opted in, somebody else's, current, passing and recent; each of
#| them established, since anything missing counts as no.
sub may-be-counted(%record, DateTime $now --> Bool) is export {
    return False unless is-public(%record);
    return False unless %record<independent> === True;
    return False unless %record<current> === True;
    return False unless (%record<outcome> // '') eq 'pass';
    is-within-window(%record<checked_at>, $now);
}

sub is-public(%record --> Bool) is export {
    %record<public> === True and %record<opted_in> === True;
}

sub is-within-window($checked-at, DateTime $now --> Bool) {
    my $checked = try DateTime.new($checked-at);
    return False without $checked;
    $now.earlier(days => ADOPTION-DAYS) <= $checked <= $now;
}
