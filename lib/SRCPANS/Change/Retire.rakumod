# Copyright Nige Ltd. Author: Nigel Hamilton.
# Can this project do without a language?  Only when nothing in use needs it.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Provider::Adapter;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Retire;

sub runtimes-in-use(%lock --> Hash) is export {
    my %users;
    for %lock<bindings>.sort(*.key) -> (:key($name), :value(%binding)) {
        %users{adapter-named(%binding<provider><adapter>)<language>}.push($name);
    }
    %users;
}

sub check-can-retire(%lock, Str $language) is export {
    my @users = (runtimes-in-use(%lock){$language} // []).list;
    return unless @users;
    stop-with('RUNTIME_STILL_NEEDED', phrase('change.is-still-needed-by', :$language, users => @users.join(', ')), needed_by => @users.Array);
}
