# Copyright Nige Ltd. Author: Nigel Hamilton.
# Asks the public archives, gently.  Every answer is kept with where and when
# it came from.  A kept answer is used again while it is fresh, and after
# that the archive is asked only whether it has changed.
use v6.d;
use JSON::Fast;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Provider::Worker;
use SRCPANS::Discovery::Settings;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Discovery::Fetch;

has IO::Path $.folder is required;          # where answers are kept
has Int $.budget     = MOST-REQUESTS;       # questions this run may ask
has Real $.between   = SECONDS-BETWEEN;
has &.ask            = &ask-with-curl;      # address, file, etag file: { ok, changed, why }
has DateTime $.now   = DateTime.now(:0timezone);
has %!last-asked;                           # source => when
has Int $.asked      = 0;

#| One document: { file, url, source, retrieved_at, digest, token }.
method document(Str $source, Str $url --> Hash) {
    my $place = $!folder.add($source).add(digest-of-text($url).substr(0, 24));
    my %kept  = self!kept($place);
    return %kept if %kept and self!is-fresh(%kept);
    self!ask-again($source, $url, $place, %kept);
}

#| The document, read as JSON.  Its contents are data and nothing else.
method json(Str $source, Str $url --> Hash) {
    my %document = self.document($source, $url);
    my $read = try from-json(%document<file>.IO.slurp);
    stop-with('SOURCE_UNAVAILABLE', phrase('discovery.did-not-answer-in-json', :$source)) without $read;
    %( |%document, :$read );
}

method !kept(IO::Path $place --> Hash) {
    my $note = $place.add('about.json');
    $note.f && $place.add('answer').f ?? read-json-file($note) !! {};
}

method !is-fresh(%kept --> Bool) { DateTime.new(%kept<retrieved_at>) > $!now.earlier(days => FRESH-DAYS) }

method !ask-again(Str $source, Str $url, IO::Path $place, %kept --> Hash) {
    $place.mkdir;
    my %last;
    for ^MOST-TRIES {
        self!take-a-turn($source);
        %last = &!ask($url, $place.add('answer.new'), $place.add('etag'));
        last if %last<ok>;
    }
    self!note-failure($place, $source, $url, %last<why>) unless %last<ok>;
    $place.add('answer.new').rename($place.add('answer')) if %last<changed>;
    self!note($source, $url, $place, %last<changed> // True);
}

#| One question is one step nearer the budget, whoever is asked.
method !take-a-turn(Str $source) {
    stop-with('BUDGET_SPENT', phrase('discovery.the-budget-is-spent', budget => $!budget)) if $!asked >= $!budget;
    $!asked++;
    my $wait = $!between - (now - (%!last-asked{$source} // 0));
    sleep $wait if $wait > 0;
    %!last-asked{$source} = now;
}

method !note(Str $source, Str $url, IO::Path $place, $changed --> Hash) {
    my $token = $place.add('etag');
    my %about =
        :$source, :$url,
        file         => $place.add('answer').Str,
        retrieved_at => $!now.truncated-to('second').Str,
        digest       => digest-of-file($place.add('answer')),
        token        => ($token.f ?? $token.slurp.trim !! ''),
        changed      => so $changed;
    write-json($place.add('about.json'), %about);
    $place.add('failed.json').unlink if $place.add('failed.json').f;
    %about;
}

#| A source that cannot be read is a failure to look, never "nothing there".
method !note-failure(IO::Path $place, Str $source, Str $url, $why) {
    write-json($place.add('failed.json'), %( :$source, :$url, at => $!now.Str, tries => MOST-TRIES, why => $why // '' ));
    stop-with('SOURCE_UNAVAILABLE', phrase('discovery.could-not-be-read', :$source, why => $why // ''), :$url);
}

sub ask-with-curl(Str $url, IO::Path $answer, IO::Path $token --> Hash) {
    my @conditions = |('--etag-compare', $token.Str if $token.f), '--etag-save', $token.Str;
    my %ended = run-bounded(
        ['curl', '-sSL', '--proto', '=https', '-A', ASKS-AS, '--max-filesize', ~MOST-SOURCE-BYTES, |@conditions, '-o', $answer.Str, '-w', '%{http_code}', '--', $url],
        '', seconds => SECONDS-TO-ANSWER);
    given %ended<out>.trim {
        when '200' { %( ok => True, changed => True )  }
        when '304' { %( ok => True, changed => False ) }
        default    { %( ok => False, why => "it answered {$_ || 'nothing'}" ) }
    }
}
