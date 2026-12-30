# Copyright Nige Ltd. Author: Nigel Hamilton.
# What happened to each capability on its way into the catalogue: one line
# an event, in order, never rewritten.  It is the maintainers' own record,
# kept on their machine and apart from public evidence.
use v6.d;
use SRCPANS::Document;

unit class SRCPANS::Discovery::Trail;

has IO::Path $.file is required;
has DateTime $.now = DateTime.now(:0timezone);

#| who did it is a tool or a person, and cost is in requests and pence.
method note(Str $about, Str $what, Str :$who = 'tools/catalogue', Str :$next = '', Int :$requests = 0, Int :$pence = 0) {
    $!file.parent.mkdir;
    $!file.spurt(canonical(%( at => $!now.truncated-to('second').Str, :$about, :$what, :$who, :$next, :$requests, :$pence )) ~ "\n", :append);
}

method events(Str :$about --> List) {
    return () unless $!file.f;
    my @events = $!file.lines.map({ read-json($_, what => 'the trail') });
    ($about.defined ?? @events.grep(*<about> eq $about) !! @events).List;
}
