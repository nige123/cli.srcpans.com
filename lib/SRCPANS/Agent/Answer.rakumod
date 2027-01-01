# Copyright Nige Ltd. Author: Nigel Hamilton.
# From a person's problem to code in their language, in one small answer.  An
# agent pays for every word it reads, so this holds what it needs to act and
# to tell the person the truth, and leaves out the rest.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Settings;
use SRCPANS::Catalogue::Search;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Agent::Answer;

my constant WORKING = <native bridged>;
my constant OTHERS  = 3;                         # near recipes named, in case the first is not the one

#| What srcpans knows about a problem.  `found` says how good the news is:
#| 'recipe' has tested code for this language, 'elsewhere' has it for another,
#| 'leads' only names packages nobody here has tested, and 'nothing' is that.
sub answer-to(Str $problem, $catalogue, Str :$language! --> Hash) is export {
    my @found = $catalogue.find($problem, target => $language).List;
    my @leads = $catalogue.find-untested($problem).head(OTHERS).map(*<capability>);
    @found    = () if @found and @leads and (is-only-faint(@found[0]) or is-nearer(@leads[0], @found[0], $problem));
    return from-leads(@leads, :$language) unless @found;

    my %recipe = @found[0]<recipe>;
    my $where  = where-it-works($catalogue, %recipe, $language);
    return from-leads(@leads, :$language) without $where;
    my %answer = from-recipe($catalogue, %recipe, $where, :$language);
    %answer<others> = @found[1 .. OTHERS].grep(*.defined).map({ .<recipe><slug> }).Array;
    %answer<tell>   = in-one-line(%recipe, %answer);
    %answer;
}

#| This language if the recipe works in it, or the first other that it does.
sub where-it-works($catalogue, %recipe, Str $language) {
    ($language, |PANS).unique.first({ $catalogue.mix(%recipe, $_)<standing> eq any(WORKING) });
}

sub from-recipe($catalogue, %recipe, Str $where, Str :$language --> Hash) {
    my %mix      = $catalogue.mix(%recipe, $where);
    my %provider = $catalogue.provider(%mix<provider>);
    my $selector = $catalogue.contract-of(%recipe).selector;
    my $is-here  = $where eq $language;
    my $snippet  = %recipe<code>{$where} // '';
    my $adds     = what-it-adds(%provider, $snippet);
    %(
        found    => $is-here ?? 'recipe' !! 'elsewhere',
        recipe   => $selector,
        title    => %recipe<title>,
        language => $where,
        snippet  => $snippet || Nil,        # `code` is every answer's outcome
        example  => %recipe<example><words> // '',
        uses     => "%provider<title> %provider<version>",
        by       => %provider<authors>.join(', '),
        licence  => %provider<rights><licence>,
        :$adds,
        source   => %provider<source_url> // '',
        checks   => %mix<evidence><passed> // 0,
        checked  => (%mix<evidence><ran_at> // '').substr(0, 10),
        gaps     => (%recipe<gaps> // []).Array,
        next     => $is-here ?? what-to-do($adds, $selector, $language, ported => %provider<archive> eq 'github') !! phrase('agent.no-tested-code-in', language => name-of($language), where => name-of($where)),
    );
}

#| What a project would have that it has not now.  Nothing, when the language
#| brings the operation with it and the code goes straight to it.
sub what-it-adds(%provider, Str $snippet --> Str) {
    return 'srcpans' if $snippet.contains('use srcpans');
    %provider<archive> eq any(ADDS-NO-PACKAGE) ?? '' !! %provider<package>;
}

#| Only new software waits for a person.
sub what-to-do(Str $adds, Str $selector, Str $language, Bool :$ported --> Str) {
    return phrase('agent.use-it-with-its-notice', language => name-of($language)) if $ported;
    return phrase('agent.just-use-it', language => name-of($language)) unless $adds;
    phrase('agent.ask-first', :$adds, command => "srcpans plan $selector --for $language --as NAME --promise PROMISE");
}

sub name-of(Str $language --> Str) { %LANGUAGE-NAMES{$language} // $language.tc }

sub from-leads(@leads, Str :$language --> Hash) {
    return %( found => 'nothing', next => phrase('agent.write-it'), tell => phrase('agent.tell-nothing') ) unless @leads;
    %(
        found => 'leads',
        leads => @leads.map({ %( task => .<title>, packages => packages-in(.<leads> // [], $language).Array ) }).Array,
        next  => phrase('agent.nobody-has-tested'),
        tell  => phrase('agent.tell-leads'),
    );
}

#| Packages in this language whose archive states a permissive licence.
sub packages-in(@packages, Str $language --> List) {
    @packages.grep({ .<language> eq $language and .<rights> eq 'permissive' }).head(OTHERS).map({ %( name => .<package>, licence => .<licence>, page => .<page> // '' ) }).List;
}

#| What the agent says to the person: only what was counted.  A token is about
#| four letters; nobody has measured the time, so it says that too.
sub in-one-line(%recipe, %answer --> Str) {
    my &line = -> $tokens { phrase('agent.tell-found', title => %recipe<title>, uses => %answer<uses>, checks => %answer<checks>, checked => %answer<checked>, :$tokens) };
    my $read = canonical(%answer).chars + line(100).chars;             # this line is read too
    line(($read / LETTERS-A-TOKEN).ceiling);
}
