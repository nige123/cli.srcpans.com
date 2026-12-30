# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($name) { $name.split('_').kv.map(-> $place, $word { $place ?? $word.tc !! $word }).join }
