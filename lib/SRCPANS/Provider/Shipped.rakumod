# Copyright Nige Ltd. Author: Nigel Hamilton.
# Small operations that travel with srcpans, one file each, in the language
# they are written in: resources/operations/LANGUAGE/NAME.  A catalogue can
# name one of them.  It can never supply one, because a public index must not
# be able to put code on somebody's machine.
#
# A file may be made of others.  Its second line then says which, as a
# comment of its language:
#     # uses: escape-html, parse-csv
use v6.d;
use MONKEY-SEE-NO-EVAL;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Provider::Shipped;

my constant %ENDINGS = %( raku => 'raku', perl => 'pl', python => 'py', javascript => 'js' );

#| 'python-op-parse-json' is the Python file called parse-json; anything
#| else is not one of these.
sub shipped-operation(Str $adapter) is export {
    return Nil unless $adapter ~~ / ^ (raku | perl | python | javascript) '-op-' (<[a..z]> <[a..z 0..9 \-]>*) $ /;
    my ($language, $name) = ~$0, ~$1;
    return Nil without text-of($language, $name);
    %( :$language, :$name );
}

sub text-of(Str $language, Str $name) {
    my $file = %?RESOURCES{"operations/$language/$name.%ENDINGS{$language}"};
    my $path = try $file.IO;                       # a resource that is not there has none
    $path ~~ IO::Path && $path.f ?? $path.slurp !! Nil;
}

#| The text of an operation and of every other it is made of.
sub sources-of(%operation --> Hash) is export {
    my %texts;
    my @wanted = %operation<name>;
    while @wanted {
        my $name = @wanted.shift;
        next if %texts{$name}:exists;
        %texts{$name} = text-of(%operation<language>, $name)
            // stop-with('UNSUPPORTED_CONTRACT', phrase('provider.this-srcpans-has-no-adapter', :$name));
        @wanted.append(used-by(%texts{$name}));
    }
    %texts;
}

sub used-by(Str $text --> List) is export {
    my $line = $text.lines.first(*.starts-with('# uses:' | '// uses:'));
    $line.defined ?? $line.split(':', 2)[1].split(',').map(*.trim).List !! ();
}

#| Change any of the text and it is another operation, to be checked again.
sub shipped-digest(%operation --> Str) is export { digest-of(sources-of(%operation)).substr(0, 16) }

#| A Raku operation, ready to call in this process.
sub routine-in-raku(%operation --> Callable) is export {
    my %texts = sources-of(%operation);
    my %ready;
    my &operation = -> Str $name { %ready{$name} //= made-from(%texts{$name}, &operation) };
    my &routine   = operation(%operation<name>);
    -> |inputs { with-its-own-code({ routine(|inputs) }) }
}

sub made-from(Str $text, &operation) { EVAL "$text\n&run" }

#| An operation refuses by dying with its code first: 'NOT_FOUND: why'.
sub with-its-own-code(&work) {
    CATCH {
        when X::SRCPANS { .rethrow }
        default         { refusal-in(.message) }
    }
    work();
}

sub refusal-in(Str $message) {
    $message ~~ / ^ (<[A..Z]> <[A..Z 0..9 _]>+) ': ' (.*) /
        ?? stop-with(~$0, ~$1)
        !! stop-with('ADAPTER_FAILED', $message);
}
