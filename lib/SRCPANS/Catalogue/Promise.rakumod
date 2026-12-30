# Copyright Nige Ltd. Author: Nigel Hamilton.
# A recipe's own promise, read from its IZ4 by the official tool.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Project::Intent;
use SRCPANS::Home;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Catalogue::Promise;

#| The file is read in a folder of its own, so no other IZ4 can answer for it.
sub read-promise(IO::Path $file --> Hash) is export {
    stop-with('INVALID_DOCUMENT', phrase('catalogue.has-no-iz4', file => $file.parent.basename)) unless $file.f;
    my $alone = private-folder('reading').add("{$*PID}-{(^1_000_000_000).pick}");
    $alone.mkdir;
    LEAVE { .unlink for $alone.dir; $alone.rmdir }
    $file.copy($alone.add('IZ4'));

    my %intent   = governing-intent($alone);
    my @promises = own-promises(%intent);
    stop-with('INVALID_DOCUMENT', phrase('catalogue.should-make-one-promise', file => $file.parent.basename)) unless @promises == 1;
    my %card = card-in($file.slurp, @promises[0]<id>);
    %( id => @promises[0]<id>, always => @promises[0]<summary>, when => @promises[0]<when>, protects => %card<protects>,
       digest => @promises[0]<digest>, sha256 => %intent<sha256> );
}

#| The same words always say the same promise, so an IZ4 the tool has read
#| once is not read again.  The answers are this machine's own, not public.
sub read-promise-once(IO::Path $file --> Hash) is export {
    return read-promise($file) unless $file.f;
    my $known = private-folder('promises').add("{digest-of-file($file)}.json");
    return read-json-file($known) if $known.f;
    my %promise = read-promise($file);
    write-json($known, %promise);
    %promise;
}

#| PROTECTS is for showing people; iz4's JSON leaves it out of discover.
sub card-in(Str $text, Str $id --> Hash) {
    my $card = $text.split("PROMISE $id")[1].split('CHANGES REQUIRE')[0];
    %( protects => $card.split('PROTECTS')[1].words.join(' ') );
}
