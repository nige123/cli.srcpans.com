# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($text) { $text.encode('utf-8').list.fmt('%02x', '') }
