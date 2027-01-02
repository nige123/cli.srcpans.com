# Copyright Nige Ltd. Author: Nigel Hamilton.
# The one list of commands.  Dispatch, help, suggestions and completion are
# all read from it, so none can drift from the others.
use v6.d;

unit module SRCPANS::CLI::Commands;

#| group, what it does in a line, how it is typed, one example, its flags,
#| and a few words more where they are needed.
constant @COMMANDS is export = (
    {
        name    => 'find',
        group   => 'Look',
        does    => 'has somebody cooked this already?',
        usage   => 'srcpans find "WHAT YOU WANT TO DO" [--for LANGUAGE] [--from PACKAGE] [--all]',
        example => 'srcpans find "parse a csv file" --for raku',
        flags   => <for from all promise revision>,
        more    => 'Searches the index kept on this machine. Nothing you type leaves it. If your organisation has a registry, what it approved comes first. --promise NAME finds only what keeps that very promise, and --revision DIGEST only that wording.',
    },
    {
        name    => 'solve',
        group   => 'Look',
        does    => 'from a problem to tested code, in one step',
        usage   => 'srcpans solve WORDS [--for LANGUAGE]',
        example => 'srcpans solve "parse a csv file" --for python',
        flags   => <for>,
        more    => 'The small answer coding agents get. With --json it is what srcpans mcp gives them.',
    },
    {
        name    => 'show',
        group   => 'Look',
        does    => 'one recipe or lead: its promise, its pans, its credits',
        usage   => 'srcpans show RECIPE [--for LANGUAGE]',
        example => 'srcpans show batch-orders --for raku',
        flags   => <for>,
    },
    {
        name    => 'deps',
        group   => 'Look',
        does    => 'review your dependencies: which still earn their place?',
        usage   => 'srcpans deps review [--export FILE]',
        example => 'srcpans deps review',
        flags   => <export>,
        more    => 'Reads META6.json or package.json, and your code. Runs nothing, sends nothing, changes nothing. --export writes a copy to share (.md, .html, .json) with only public package names in it.',
    },
    {
        name    => 'alerts',
        group   => 'Look',
        does    => 'has the original software changed, or been found unsafe?',
        usage   => 'srcpans alerts [--site ADDRESS]',
        example => 'srcpans alerts',
        flags   => <site>,
        more    => 'Covers packages in use and those your own code replaced. The whole list comes here to be compared, so the site never learns what you use. Exits 3 when there is a known flaw.',
    },

    {
        name    => 'status',
        group   => 'Adopt',
        does    => 'what this project uses, and why',
        usage   => 'srcpans status',
        example => 'srcpans status',
        flags   => (),
    },
    {
        name    => 'plan',
        group   => 'Adopt',
        does    => 'what adopting a recipe would mean; changes nothing',
        usage   => 'srcpans plan RECIPE --for LANGUAGE --as NAME --promise PROMISE [--from PACKAGE]',
        example => 'srcpans plan batch-orders@1 --for raku --as page-results --promise every-result.example.com',
        flags   => <for as promise from>,
    },
    {
        name    => 'prepare',
        group   => 'Adopt',
        does    => 'lay a plan out beside the project, ready to test',
        usage   => 'srcpans prepare NAME --plan PLAN_ID',
        example => 'srcpans prepare page-results --plan 3f0c…',
        flags   => <plan>,
        more    => 'PLAN_ID is what plan gave you, or a file that holds the plan.',
    },
    {
        name    => 'test',
        group   => 'Adopt',
        does    => 'try what is prepared against your promise',
        usage   => 'srcpans test NAME [--against locked|reference]',
        example => 'srcpans test page-results',
        flags   => <against>,
    },
    {
        name    => 'review',
        group   => 'Adopt',
        does    => 'exactly what would change, for a person to judge',
        usage   => 'srcpans review NAME',
        example => 'srcpans review page-results',
        flags   => (),
    },

    {
        name    => 'baseline',
        group   => 'Decide',
        does    => "which of this project's tests fail already, and why",
        usage   => 'srcpans baseline',
        example => 'srcpans baseline',
        flags   => (),
        more    => 'Each runs on a copy, with no network and an empty /tmp. One that fails is run twice more, to see whether it fails the same way.',
    },
    {
        name    => 'accept',
        group   => 'Decide',
        does    => 'put a change into use once a person has approved it',
        usage   => 'srcpans accept CHANGE_ID',
        example => 'srcpans accept 9b1d…',
        flags   => (),
        more    => 'Running this is not an approval. A listed reviewer signs one first; review shows how.',
    },
    {
        name    => 'rollback',
        group   => 'Decide',
        does    => 'prepare the way back to what was in use before',
        usage   => 'srcpans rollback CHANGE_ID',
        example => 'srcpans rollback 9b1d…',
        flags   => (),
    },
    {
        name    => 'inhouse',
        group   => 'Decide',
        does    => 'bring one operation home as readable code',
        usage   => 'srcpans inhouse NAME --to raku|python [--module MODULE] [--candidate FILE] [--from SOURCE]',
        example => 'srcpans inhouse order-batches --to raku',
        flags   => <to module candidate from>,
        more    => '--candidate offers code you wrote. --from OWNER/REPO@COMMIT:PATH#FUNCTION says what it was made from, and checks that its licence allows it. Give --from alone to look first.',
    },
    {
        name    => 'port',
        group   => 'Make and share',
        does    => 'write the bit you need again in your language',
        usage   => 'srcpans port NAME --from OWNER/REPO@VERSION:PATH#FUNCTION [--for LANGUAGE] [--into FOLDER], or port check FOLDER',
        example => 'srcpans port chunk-evenly --from more-itertools/more-itertools@v11.2.1:more_itertools/more.py#chunked_even',
        flags   => <from into for>,
        more    => 'For when your language has no module and another does. Raku, unless --for says otherwise. It copies nothing unless the licence is permissive, word for word. check tries your code on your answers.',
    },
    {
        name    => 'contribute',
        group   => 'Make and share',
        does    => 'make a copy of code you own, fit to give away',
        usage   => 'srcpans contribute NAME --into FOLDER [--module MODULE], or contribute check FOLDER',
        example => 'srcpans contribute order-batches --into ../to-give --module Orders::Batches',
        flags   => <into module>,
        more    => 'Holds back anything that names you. A listed person signs the exact copy; check says whether they have. srcpans never sends it.',
    },
    {
        name    => 'retire',
        group   => 'Decide',
        does    => 'can this project do without a language?',
        usage   => 'srcpans retire LANGUAGE',
        example => 'srcpans retire python',
        flags   => (),
    },

    {
        name    => 'init',
        group   => 'Set up',
        does    => 'set this repository up for coding agents',
        usage   => 'srcpans init [--purpose TEXT --people TEXT --namespace DOMAIN]',
        example => 'srcpans init',
        flags   => <purpose people namespace>,
        more    => 'Keeps one marked part of AGENTS.md and CLAUDE.md, and one entry in .mcp.json; the rest is yours. With --purpose, --people and --namespace it also starts the IZ4.',
    },
    {
        name    => 'prompt',
        group   => 'Set up',
        does    => 'Ask your AI to check srcpans first',
        usage   => 'srcpans prompt [RECIPE] [--for LANGUAGE]',
        example => 'srcpans prompt parse-csv --for raku',
        flags   => <for>,
        more    => 'Prints an instruction to paste into your coding assistant, or to keep in CLAUDE.md or AGENTS.md.',
    },
    {
        name    => 'refresh',
        group   => 'Set up',
        does    => 'bring the public index up to date',
        usage   => 'srcpans refresh [--site ADDRESS]',
        example => 'srcpans refresh',
        flags   => <site>,
        more    => 'Fetches the whole index, so the site never learns what you search for.',
    },
    {
        name    => 'export',
        group   => 'Set up',
        does    => 'an operation you own, as an ordinary Raku module',
        usage   => 'srcpans export NAME --into FOLDER',
        example => 'srcpans export order-batches --into ../batches',
        flags   => <into>,
    },
    {
        name    => 'update',
        group   => 'Set up',
        does    => 'bring srcpans itself up to date',
        usage   => 'srcpans update',
        example => 'srcpans update',
        flags   => (),
    },

    {
        name    => 'registry',
        group   => 'Your organisation',
        does    => 'your organisation’s own private registry',
        usage   => 'srcpans registry [status | propose WHAT | take RELEASE --as NAME | check | news | usage [--send]]',
        example => 'srcpans registry check',
        flags   => <for compared send as promise>,
        more    => 'Set SRCPANS_REGISTRY to its address. propose takes a recipe --for a language, or an operation whose code is your own. check stops a build that uses what nobody approved. usage shows what it would say, and says it only with --send.',
    },

    {
        name    => 'trust',
        group   => 'Evidence',
        does    => 'whose signature counts here, and is the tool ready?',
        usage   => 'srcpans trust doctor',
        example => 'srcpans trust doctor',
        flags   => (),
        more    => 'The list is yours, in ~/.config/srcpans/trust.json or SRCPANS_TRUST. Nothing that arrives with evidence can add to it.',
    },
    {
        name    => 'evidence',
        group   => 'Evidence',
        does    => 'sign what was checked here, failures too',
        usage   => 'srcpans evidence [show | make NAME --profile WHO | take FOLDER | export --into FOLDER | preview FOLDER | withdraw DIGEST --because CODE --profile WHO | send [FOLDER --agree DIGEST] | waiting | stop | fetch PROMISE]',
        example => 'srcpans evidence make order-batches --profile local --mapping exact',
        flags   => <profile prepared only-say mapping because into pack destination agree>,
        more    => '--prepared signs the trial of a change that is not in use. --only-say claims a use and checks nothing. --mapping says how your promise compares with the recipe’s. It stays on this machine until you send it to your organisation’s own registry: send shows what would go, and sends exactly that with --agree. stop holds back what has not gone.',
    },
    {
        name    => 'promises',
        group   => 'Evidence',
        does    => 'who keeps a promise, and who relies on it?',
        usage   => 'srcpans promises who-uses PROMISE [--revision DIGEST]',
        example => 'srcpans promises who-uses every-item.batch-orders.recipes.srcpans.com',
        flags   => <revision pack>,
        more    => 'Answers from the signed evidence on this machine, and says so. Others may know more.',
    },
    {
        name    => 'release',
        group   => 'Evidence',
        does    => 'one recipe as a folder of its own, signed or checked',
        usage   => 'srcpans release [write RECIPE --for LANGUAGE --into FOLDER [--draft] | make RECIPE --for LANGUAGE --into FOLDER --profile WHO | verify FOLDER]',
        example => 'srcpans release verify ./make-slug',
        flags   => <for into profile draft>,
        more    => 'write gives you code, tests, credits and licences that need nothing from srcpans. make signs them. verify says whether a folder is still that release, offline. --draft writes one that is not ready, and says why.',
    },
    {
        name    => 'upstream',
        group   => 'Evidence',
        does    => 'news about a package: what here came from it?',
        usage   => 'srcpans upstream [assess FILE | publisher FILE --package PACKAGE --record FILE]',
        example => 'srcpans upstream assess news.json',
        flags   => <pack package record>,
        more    => 'assess finds what runs it, and your own code that took its place. publisher checks who uploaded a file, from PyPI’s signed record. Neither changes anything.',
    },

    {
        name    => 'help',
        group   => 'More',
        does    => 'this list, or more on one command',
        usage   => 'srcpans help [COMMAND]',
        example => 'srcpans help plan',
        flags   => (),
    },
    {
        name    => 'propose',
        group   => 'Make and share',
        does    => 'you wrote a package: what could it offer here?',
        usage   => 'srcpans propose ARCHIVE:NAME',
        example => 'srcpans propose cpan:Text-CSV_XS',
        flags   => (),
        more    => 'Asks cpan, pypi or zef about that one package and compares its description with what srcpans lists. It publishes nothing.',
    },
    {
        name    => 'mcp',
        group   => 'More',
        does    => 'answer a coding agent that speaks MCP',
        usage   => 'srcpans mcp',
        example => 'claude mcp add srcpans -- srcpans mcp',
        flags   => (),
        more    => 'An agent starts this, not a person. It offers solve and alerts, which only look. srcpans init puts it in .mcp.json.',
    },
    {
        name    => 'version',
        group   => 'More',
        does    => 'which srcpans this is',
        usage   => 'srcpans version',
        example => 'srcpans version',
        flags   => (),
    },
    {
        name    => 'completion',
        group   => 'More',
        does    => 'tab completion for your shell',
        usage   => 'srcpans completion bash|zsh',
        example => 'source <(srcpans completion bash)',
        flags   => (),
    },
);

#| Flags every command takes: how to answer, and where to look.
constant COMMON-FLAGS is export = <json brief plain help offline project catalogue>;

#| Flags that stand alone; every other flag is followed by its value.
constant BARE-FLAGS   is export = set <all json brief plain help offline send prepared only-say draft>;

sub command-named(Str $name) is export { @COMMANDS.first(*<name> eq $name) }

#| The command somebody probably meant.
sub nearest-command(Str $typed) is export {
    my $near = @COMMANDS.map(*<name>).map({ $_ => distance($_, $typed) }).min(*.value);
    $near.value <= 2 ?? $near.key !! Nil;
}

#| How many letters must change to turn one word into the other.
sub distance(Str $a, Str $b --> Int) {
    my @row = 0 .. $b.chars;
    @row = next-row(@row, $_, $b) for $a.comb;
    @row.tail;
}

sub next-row(@row, Str $letter, Str $b --> Array) {
    my @next = @row[0] + 1;
    for $b.comb.kv -> $j, $other {
        my $kept = @row[$j] + ($letter eq $other ?? 0 !! 1);
        @next.push(min(@row[$j + 1] + 1, @next[$j] + 1, $kept));
    }
    @next;
}
