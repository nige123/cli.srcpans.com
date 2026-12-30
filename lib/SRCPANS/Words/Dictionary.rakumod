# Copyright Nige Ltd. Author: Nigel Hamilton.
# Every sentence srcpans says, asked for by a dotted key:
#
#     phrase('catalogue.there-is-no-recipe-called', selector => 'frob')
#
# The first part of the key names the part of srcpans that speaks.  A name in
# braces is a slot.  A value goes in as it is and is never read for slots of
# its own, so what a person typed cannot ask for another value.
use v6.d;
use SRCPANS::Words::Catalogues;

unit module SRCPANS::Words::Dictionary;

my regex slot { '{' ( <[a..z]> <[a..z 0..9 \-]>* ) '}' }

#| The sentences read so far, by part.  Checks run on several threads, and a
#| hash changed by two at once can bring Rakudo down, so one goes at a time.
my %read;
my $one-at-a-time = Lock.new;

sub phrase(Str $key, *%with --> Str) is export {
    my $template = template-at($key);
    return $template unless $template.contains('{');
    $template.subst(/<slot>/, -> $found { value-for(~$found<slot>[0], %with, $key) }, :g);
}

#| The names of the slots a sentence has.
sub slots-at(Str $key --> List) is export {
    template-at($key).match(/<slot>/, :g).map({ ~.<slot>[0] }).unique.List;
}

sub template-at(Str $key --> Str) {
    my ($part, $name) = $key.split('.', 2);
    my %sentences = $one-at-a-time.protect({ %read{$part} //= sentences-of($part) });
    %sentences{$name} // die "srcpans has no words for '$key'";
}

sub value-for(Str $slot, %with, Str $key --> Str) {
    die "The words '$key' were given nothing for $slot" unless %with{$slot}:exists;
    (%with{$slot} // '').Str;
}
