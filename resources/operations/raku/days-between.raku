# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($from, $to) { (Date.new($to) - Date.new($from)).Int }
