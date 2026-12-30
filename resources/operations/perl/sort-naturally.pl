# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($names) { return [sort { key_for($a) cmp key_for($b) } @$names] };

# Every number padded to the same width sorts as a number.
sub key_for ($name) { return $name =~ s/(\d+)/sprintf '%020s', $1/ger }
