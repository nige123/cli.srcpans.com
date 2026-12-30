# Copyright Nige Ltd. Author: Nigel Hamilton.
# One kind of failure, with a stable code a program can act on.
use v6.d;
use SRCPANS::Settings;

class X::SRCPANS is Exception {
    has Str $.code is required;
    has Str $.message is required;
    has %.detail;

    method exit-code(--> Int) { %EXIT-FOR{$!code} // 1 }
}

#| Stop here, with a code for programs and a sentence for people.
sub stop-with(Str $code, Str $message, *%detail) is export {
    X::SRCPANS.new(:$code, :$message, :%detail).throw;
}
