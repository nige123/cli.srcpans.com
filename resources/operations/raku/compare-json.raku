# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($before, $after) { differences($before, $after, '').Array }

multi differences(%before, %after, Str $path) {
    (%before.keys ∪ %after.keys).keys.sort.map(-> $name { |at-one-name(%before, %after, $name, "$path.$name") }).List;
}

sub at-one-name(%before, %after, Str $name, Str $here) {
    return (['added',   $here.substr(1)],) unless %before{$name}:exists;
    return (['removed', $here.substr(1)],) unless %after{$name}:exists;
    differences(%before{$name}, %after{$name}, $here);
}

multi differences(@before, @after, Str $path) { differences(@before.pairs.map({ .key.Str => .value }).Hash, @after.pairs.map({ .key.Str => .value }).Hash, $path) }
multi differences($before, $after, Str $path) { $before eqv $after ?? () !! (['changed', $path.substr(1)],) }
