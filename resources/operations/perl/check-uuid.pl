# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($text) { return $text =~ /\A[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}\z/i ? JSON::PP::true : JSON::PP::false };
