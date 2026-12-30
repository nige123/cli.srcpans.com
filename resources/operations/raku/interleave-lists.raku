# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run(@lists) { roundrobin(@lists.map(*.List)).map(*.Slip).Array }
