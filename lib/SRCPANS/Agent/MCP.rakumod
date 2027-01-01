# Copyright Nige Ltd. Author: Nigel Hamilton.
# srcpans for an agent that speaks the Model Context Protocol: one JSON
# message a line, in and out.  Its tools only look.
# Adopting and approving stay with the command and with a person.
use v6.d;
use JSON::Fast;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Words::Dictionary;

unit class SRCPANS::Agent::MCP;

my constant SPOKEN = <2025-11-25 2025-06-18 2025-03-26 2024-11-05>;     # newest first

has Str $.version is required;           # of srcpans
has &.do is required;                    # runs a command, given its words, and gives its result

#| A tool that needs to be told nothing.
sub asks-nothing(Str $name, Str $description --> Hash) { %( :$name, :$description, inputSchema => { type => 'object', properties => {} } ) }

#| The tools, and how each one's arguments become a command.
my constant TOOLS = (
    {
        name        => 'solve',
        description => 'agent.solve-does',
        inputSchema => {
            type       => 'object',
            properties => {
                problem  => { type => 'string', description => 'agent.what-problem' },
                language => { type => 'string', description => 'agent.what-language' },
            },
            required   => ['problem', 'language'],
        },
    },
    {
        name        => 'inspect',
        description => 'agent.inspect-does',
        inputSchema => {
            type       => 'object',
            properties => {
                recipe   => { type => 'string', description => 'agent.what-recipe' },
                language => { type => 'string', description => 'agent.what-language' },
            },
            required   => ['recipe'],
        },
    },
    asks-nothing('alerts', 'agent.alerts-does'),
    asks-nothing('status', 'agent.status-does'),
    asks-nothing('policy', 'agent.policy-does'),
    asks-nothing('news',   'agent.news-does'),
    asks-nothing('review', 'agent.review-does'),
    {
        name        => 'who-uses',
        description => 'agent.who-uses-does',
        inputSchema => { type => 'object', properties => { promise => { type => 'string', description => 'agent.which-promise' } }, required => ['promise'] },
    },
);

#| Answer until there is nobody left to ask.
method listen($in = $*IN, $out = $*OUT) {
    while $in.get -> $line {
        next unless $line.trim;
        my $answer = self.reply-to($line);
        next without $answer;
        $out.say(to-json($answer, :!pretty));
        $out.flush;
    }
}

#| The answer to one message; none to a notice, which wants none.
method reply-to(Str $line) {
    my $asked = try from-json($line);
    return trouble(Nil, -32700, 'Parse error') without $asked;
    return trouble(Nil, -32600, 'Invalid Request') unless $asked ~~ Associative and ($asked<method> // '') ~~ Str;
    return Nil unless $asked<id>:exists;
    given $asked<method> {
        when 'initialize' { answer($asked, self!who-this-is($asked<params> // {})) }
        when 'ping'       { answer($asked, {}) }
        when 'tools/list' { answer($asked, { tools => TOOLS.map(&in-words).Array }) }
        when 'tools/call' { self!use-a-tool($asked) }
        default           { trouble($asked<id>, -32601, "Method not found: $_") }
    }
}

method !who-this-is(%params --> Hash) {
    my $wanted = %params<protocolVersion> // '';
    %(
        protocolVersion => $wanted eq any(SPOKEN) ?? $wanted !! SPOKEN[0],
        capabilities    => { tools => {} },
        serverInfo      => { name => 'srcpans', version => $!version },
        instructions    => phrase('agent.instructions'),
    )
}

method !use-a-tool(%asked) {
    my $name  = %asked<params><name> // '';
    my %given = %asked<params><arguments> // {};
    my @words = words-for($name, %given);
    return trouble(%asked<id>, -32602, "Unknown tool or missing argument: $name") unless @words;

    CATCH { when X::SRCPANS { return answer(%asked, said({ code => .code, message => .message }, :isError)) } }
    my %result = &!do(@words);
    answer(%asked, said(%result.grep({ .key ne 'schema' | 'ok' | 'project_changed' }).hash));
}

#| What a person would type for this tool.  A value is one word of its own
#| after `--`, so it can never be taken for a flag.
sub words-for(Str $name, %given --> List) {
    given $name {
        when 'alerts' | 'status' { ($_,) }
        when 'policy'            { <registry check> }
        when 'news'              { <registry news> }
        when 'review'            { <deps review> }
        when 'who-uses'          { %given<promise> ~~ Str && %given<promise>.trim ?? ('promises', '--', 'who-uses', %given<promise>) !! () }
        when 'inspect'           {
            my ($recipe, $language) = %given<recipe>, (%given<language> // '');
            return () unless all($recipe, $language) ~~ Str and $recipe.trim;
            ('show', |("--for={$language.lc}" if $language.trim), '--', $recipe)
        }
        when 'solve'  {
            my ($problem, $language) = %given<problem language>;
            return () unless all($problem, $language) ~~ Str and $problem.trim and $language.trim;
            ('solve', "--for={$language.lc}", '--', $problem)
        }
        default { () }
    }
}

sub said(%result, Bool :$isError = False --> Hash) { %( content => [{ type => 'text', text => canonical(%result) },], :$isError ) }

#| The tools with their words in, which are kept with every other sentence.
sub in-words($thing) {
    return $thing.map({ .key => .key eq 'description' ?? phrase(.value) !! in-words(.value) }).hash if $thing ~~ Associative;
    $thing;
}

sub answer(%asked, %result --> Hash)             { %( jsonrpc => '2.0', id => %asked<id>, :%result ) }
sub trouble($id, Int $code, Str $message --> Hash) { %( jsonrpc => '2.0', :$id, error => { :$code, :$message } ) }
