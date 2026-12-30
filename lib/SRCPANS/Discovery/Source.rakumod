# Copyright Nige Ltd. Author: Nigel Hamilton.
# What every source of software can be asked.  Another ecosystem is another
# class that does this role; the pipeline does not change.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Discovery::Fetch;
use SRCPANS::Discovery::Licence;

unit role SRCPANS::Discovery::Source;

has SRCPANS::Discovery::Fetch $.fetch is required;

method name(--> Str)         { ... }          # as it is written in a suggestion: pypi
method language(--> Str)     { ... }
method restrictions(--> Str) { ... }          # what its owners ask of a program that reads it

#| What the archive says about one package: a lead, or nothing if there is
#| no such package.
method package(Str $id) { ... }

#| Packages that sound like a capability; none where a source has no search.
method search(%capability --> List) { () }

#| A lead: who, what, which release and under what licence, and how we know.
#| It has not been run, and it says so.
method lead(%about, %document --> Hash) {
    my %rights = licence-from(|%about<licences>);
    %(
        source          => self.name,
        language        => self.language,
        id              => %about<id>,
        package         => %about<package>,
        summary         => plain-words(%about<summary> // ''),
        version         => (%about<version> // '').Str,
        released        => (%about<released> // '').Str.substr(0, 10),
        publisher       => plain-words(%about<publisher> // ''),
        repository      => web-address(%about<repository> // ''),
        page            => %about<page>,
        artefact        => %about<artefact> // %(),
        licence         => %rights<licence>,
        rights          => %rights<class>,
        rights_why      => %rights<why>,
        security        => %about<security> // %( state => 'not-assessed', why => 'no public list of flaws covers it' ),
        retrieved_at    => %document<retrieved_at>,
        retrieved_from  => %document<url>,
        metadata_digest => digest-of(%about),
    );
}

#| Upstream words are shown, never obeyed: one short line, no markup.
sub plain-words(Str() $text --> Str) is export {
    my $line = $text.subst(/ <[\x[00]..\x[1F] \x[7F]..\x[9F]]>+ /, ' ', :g).subst(/ '<' <-[>]>* '>' /, '', :g).words.join(' ');
    $line.chars > 160 ?? $line.substr(0, 157) ~ '…' !! $line;
}

#| git://, git@ and .git forms as the page a person can open, or nothing.
sub web-address(Str() $said --> Str) is export {
    my $address = $said.trim.subst(/ ^ [ 'git+' ]? [ 'git' | 'ssh' | 'http' | 'https' ] '://' [ 'git@' ]? /, 'https://')
        .subst(/ ^ 'git@' (<-[:]>+) ':' /, { "https://$0/" }).subst(/ '.git' '/'? $ /, '');
    $address ~~ / ^ 'https://' <[\w . \-]>+ '/' <[\w . \- / ~]>+ $ / ?? $address !! '';
}
