# Copyright Nige Ltd. Author: Nigel Hamilton.
# What software needs to do, whether or not anyone has checked a way to do
# it: the capabilities, the packages that may solve each, and what has been
# withdrawn.  Read from the reviewed files in catalogue/.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Catalogue::Capabilities;

#| Every capability, in the order of its category's file.
sub capabilities-in(IO::Path $catalogue --> List) is export {
    my @all = categories-in($catalogue).map(-> %file {
        |%file<capabilities>.map({ %( |$_, category => %file<category> ) })
    });
    my $twice = @all.map(*<slug>).repeated.head;
    stop-with('INVALID_DOCUMENT', phrase('catalogue.a-capability-is-there-twice', slug => $twice)) if $twice;
    @all.List;
}

sub categories-in(IO::Path $catalogue --> List) is export {
    my $folder = $catalogue.add('capabilities');
    return () unless $folder.d;
    $folder.dir(test => *.ends-with('.json')).sort.map({ read-json-file($_) }).List;
}

#| capability => { leads, reference }.  A lead has been looked up and not run.
sub leads-in(IO::Path $catalogue --> Hash) is export {
    my $folder = $catalogue.add('leads');
    return %() unless $folder.d;
    $folder.dir(test => *.ends-with('.json')).sort.map({ my %file = read-json-file($_); %file<capability> => %file }).hash;
}

sub withdrawn-in(IO::Path $catalogue --> List) is export {
    my $file = $catalogue.add('withdrawn.json');
    $file.f ?? read-json-file($file)<withdrawn>.List !! ();
}

#| Withdrawing a package takes out every release of it.
sub is-withdrawn(@withdrawn, Str $what --> Bool) is export {
    so @withdrawn.first({ .<what> eq $what or $what.starts-with(.<what> ~ '@') });
}
