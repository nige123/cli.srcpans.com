# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($value) { leaves($value, '').Hash }

multi leaves(Associative $value, Str $path) { $value.kv.map(-> $name, $inner { |leaves($inner, $path ~ '.' ~ $name) }) }
multi leaves(Positional $value, Str $path)  { $value.kv.map(-> $place, $inner { |leaves($inner, $path ~ '.' ~ $place) }) }
multi leaves($value, Str $path)             { ($path.substr(1) => $value,) }
