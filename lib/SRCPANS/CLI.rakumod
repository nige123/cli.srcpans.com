# Copyright Nige Ltd. Author: Nigel Hamilton.
# From what was typed to one answer and one exit code.  A program gets
# JSON or a record; a person gets a screen; trouble goes to stderr.
use v6.d;
use SRCPANS::Settings;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Agent::MCP;
use SRCPANS::CLI::Actions;
use SRCPANS::CLI::Arguments;
use SRCPANS::CLI::Commands;
use SRCPANS::CLI::Completion;
use SRCPANS::CLI::Dress;
use SRCPANS::CLI::Screens;
use SRCPANS::CLI::Welcome;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::CLI;

sub run-srcpans(@typed --> Int) is export {
    my $form = answer-form(@typed);
    CATCH {
        when X::SRCPANS { return say-trouble($_, $form, @typed) }
        default         { return say-trouble(
            X::SRCPANS.new(code => 'INTERNAL_ERROR', message => phrase('arguments.something-went-wrong-inside-srcpans', message => .message)),
            $form,
            @typed,
        ) }
    }
    my $asked = SRCPANS::CLI::Arguments.read(@typed);
    %*ENV<SRCPANS_COLOR> = '0' if $asked.flag('plain');
    return answer($asked, $form) if $asked.command.defined and not $asked.flag('help') and $asked.command ne 'help' | 'completion' | 'mcp';

    show-words($asked, $form);
    0;
}

#| Help, completion, the welcome and a talk with an agent are not results.
sub show-words($asked, Str $form) {
    given $asked.command {
        when 'mcp'                                         { serve-an-agent() }
        when 'completion'                                  { print completion-for($asked.word('shell')) }
        when not .defined and not $asked.flag('help')      { welcome() }
        default {
            my $about = $asked.command.defined && $asked.command ne 'help' ?? $asked.command !! $asked.words[0];
            must-be-a-command($about) if $about.defined;
            show-screen(help-screen($about));
        }
    }
}

#| Each question gets its own actions, so a project that changes while the
#| agent works is seen as it is.
sub serve-an-agent() {
    my &do = -> @words {
        my $asked = SRCPANS::CLI::Arguments.read(@words);
        SRCPANS::CLI::Actions.new(:$asked)."$asked.command()"();
    };
    SRCPANS::Agent::MCP.new(version => VERSION, :&do).listen;
}

sub answer($asked, Str $form --> Int) {
    must-be-a-command($asked.command);
    my %result = SRCPANS::CLI::Actions.new(:$asked)."$asked.command()"();
    say-result(%result, $form, $asked.command);
    %EXIT-FOR{%result<code>} // 1;
}

sub must-be-a-command(Str $name) {
    return if command-named($name);
    my $near = nearest-command($name);
    stop-with(
        'INVALID_ARGUMENT',
        phrase('arguments.there-is-no-command-called', :$name, near => ($near ?? "Did you mean: srcpans $near" !! 'See them all: srcpans help')),
    );
}

sub say-result(%result, Str $form, Str $command) {
    given $form {
        when 'json'  { say canonical(%result) }
        when 'brief' { say brief-record(%result) }
        when $command eq 'prompt' and not is-on-a-terminal() { say %result<prompt> }     # so >> AGENTS.md gets the words alone
        default      { show-screen(screen-for($command, %result)) }
    }
}

#| One record a line, tab between fields: the code, what it is about, its
#| ID if it has one, and the sentence.  docs/cli.md pins this order.
sub brief-record(%r --> Str) {
    return %r<recipes>.map({ (
        .<recipe>,
        .<pans>.map({ "{.<target>}={.<standing>}" }).join(','),
        .<title>,
    ).join("\t") }).join("\n") if %r<recipes> ~~ Positional;
    return %r<capabilities>.map({ (.<slug>, .<recipe> ?? 'recipe' !! 'lead', .<why>).join("\t") }).join("\n") if %r<capabilities> ~~ Positional;
    return %r<prompt> if %r<prompt>;
    (%r<code>, %r<binding> // %r<recipe> // '', %r<change> // %r<id> // '', %r<message>).map({ .Str.trans("\t\n" => '  ') }).join("\t");
}

sub say-trouble(X::SRCPANS $trouble, Str $form, @typed --> Int) {
    if $form eq 'json' {
        my $schema = 'plan' (elem) @typed ?? 'srcpans.plan/1' !! 'srcpans.result/1';
        say canonical({ :$schema, ok => False, code => $trouble.code, message => $trouble.message, project_changed => False, |$trouble.detail });
        return $trouble.exit-code;
    }
    my $command = @typed.first({ not .starts-with('--') });
    note "{('srcpans', |($_ with $command)).join(' ')}: {$trouble.message}";
    $trouble.exit-code;
}
