# Copyright Nige Ltd. Author: Nigel Hamilton.
# Takes a capability from a name to software somebody could check, a stage at
# a time.  Each stage writes down what it found before the next begins, so a
# run that stops, or spends its budget, goes on from there.
#
# The stages after rights are people's and tools/gather-evidence's.  This
# reads whether they are done, and never says so for them.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Discovery::Trail;

unit class SRCPANS::Discovery::Pipeline;

constant STAGES is export = <identify discover resolve inspect rights contract adapter tests verify record review publish monitor>;

has IO::Path $.folder is required;           # one file a capability
has SRCPANS::Discovery::Trail $.trail is required;
has @.sources is required;                   # each does SRCPANS::Discovery::Source
has $.tasks;                                 # Rosetta Code, when it is asked
has %.references;                            # slug => the task about the same thing
has %.suggestions;                           # slug => names to look up

#| Everything known about where one capability has got to.
method progress(Str $slug --> Hash) {
    my $file = $!folder.add("$slug.json");
    $file.f ?? read-json-file($file) !! %( :$slug, stages => %() );
}

method !keep(%progress, Str $stage, *%found --> Hash) {
    %progress<stages>{$stage} = %( at => $!trail.now.truncated-to('second').Str, |%found );
    write-json($!folder.add("%progress<slug>.json"), %progress);
    %progress;
}

#| Look for software for one capability.  Stages already done are not done
#| again unless they are asked for.
method look-into(%capability, Bool :$again --> Hash) {
    my %progress = self.progress(%capability<slug>);
    %progress<stages> = %() if $again;
    self!identify(%progress, %capability) without %progress<stages><identify>;
    self!discover(%progress, %capability) without %progress<stages><discover>;
    self!settle(%progress)                without %progress<stages><rights>;
    %progress;
}

method !identify(%progress, %capability) {
    my $named = %!references{%capability<slug>};
    my $task  = ($!tasks and $named) ?? $!tasks.task-called($named) !! Nil;
    self!keep(%progress, 'identify', title => %capability<title>, |(reference => $task if $task));
    $!trail.note(%capability<slug>, $task ?? "Capability identified, with a Rosetta Code task to refer to" !! 'Capability identified');
}

method !discover(%progress, %capability) {
    my @leads = @!sources.map({ |self!from-source($_, %capability) });
    self!keep(%progress, 'discover', leads => @leads.Array);
    $!trail.note(%capability<slug>, "{+@leads} packages found by looking in {@!sources.map(*.name).join(', ')}");
}

#| Suggested names first, then what the source's own search turns up.
method !from-source($source, %capability --> List) {
    my @names = (%!suggestions{%capability<slug>} // []).grep(*.starts-with("{$source.name}:")).map(*.substr($source.name.chars + 1));
    my @named = @names.map({ self!looked-up($source, $_, %capability) });
    my @found = $source.search(%capability).map({ %( |$_, found_by => 'search' ) });
    (|@named, |@found).unique(as => *<package>).List;
}

method !looked-up($source, Str $name, %capability) {
    CATCH {
        when X::SRCPANS {
            .rethrow if .code eq 'BUDGET_SPENT';
            $!trail.note(%capability<slug>, "{$source.name}:$name was suggested and could not be read: {.message}");
            return Empty;
        }
    }
    my $lead = $source.package($name);
    return %( |$lead, found_by => 'suggestion' ) if $lead;
    $!trail.note(%capability<slug>, "{$source.name}:$name was suggested and is not there");
    Empty;
}

#| Identity, inspection and rights are read from what was fetched.  The same
#| project under two names is one provider, not two.
method !settle(%progress) {
    my @leads = %progress<stages><discover><leads>.list.unique(as => { .<language> ~ ' ' ~ (.<repository>.lc || .<package>) });
    self!keep(%progress, 'resolve', packages => @leads.map(*<package>).Array);
    self!keep(%progress, 'inspect', read => 'metadata only; no source was fetched and nothing was run');
    my %by-rights = @leads.classify(*<rights>).map({ .key => +.value });
    self!keep(%progress, 'rights', leads => @leads.Array, counts => %by-rights);
    $!trail.note(%progress<slug>, "Rights read: {%by-rights.sort.map({ "{.value} {.key}" }).join(', ') || 'nothing to read'}",
        next => 'a person reads the leads, then writes the contract and its cases');
}

#| Which stages are done, as anyone can check for themselves.
method standing(%capability, %index --> Hash) {
    my %done   = self.progress(%capability<slug>)<stages>.keys.map(* => True);
    my $recipe = %capability<recipe>.defined ?? %index<recipes>{%capability<recipe>} !! Nil;
    if $recipe {
        %done{$_} = True for <identify contract adapter tests>;
        my @evidence = %index<evidence>.values.grep(*<recipe> eq $recipe<slug>);
        %done{$_} = True for |(<verify record> if @evidence), |(<publish monitor> if @evidence.first(*<outcome> eq 'pass'));
    }
    %( done => STAGES.grep({ %done{$_} }).Array, next => STAGES.first({ not %done{$_} }) // '' );
}
