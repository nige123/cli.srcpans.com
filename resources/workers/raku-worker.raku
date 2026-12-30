# Copyright Nige Ltd. Author: Nigel Hamilton.
# Tries one Raku routine in the sandbox: local code nobody has approved yet,
# or a native adapter when srcpans itself is not running on Rakudo.
# It is given the file, the module and the routine; it answers
# each question it is asked, in one run.
use v6.d;
use MONKEY-SEE-NO-EVAL;
use JSON::Fast;

#| An operation that travels with srcpans is handed over as text.
multi MAIN() {
    my %question = from-json($*IN.slurp);
    my &routine  = shipped(%question<sources>)(%question<operation>);
    print to-json({ answers => %question<many>.map({ answer-of-shipped(&routine, $_) }).Array }, :!pretty);
}

sub shipped(%sources --> Callable) {
    my %ready;
    my &operation = -> Str $name { %ready{$name} //= made-from(%sources{$name}, &operation) };
    &operation;
}

sub made-from(Str $text, &operation) { EVAL "$text\n&run" }

sub answer-of-shipped(&routine, @inputs) {
    CATCH { default { return refusal-in(.message) } }
    %( result => routine(|@inputs) );
}

sub refusal-in(Str $words --> Hash) {
    my $found = $words.match(/ ^ (<[A..Z]> <[A..Z 0..9 _]>+) ': ' (.*) /);
    $found ?? %( error => ~$found[0], message => ~$found[1] ) !! %( error => 'ADAPTER_FAILED', message => $words );
}

multi MAIN(Str $folder) {
    my %question = from-json($*IN.slurp);
    my ($module, $routine) = %question<operation>.split('#');
    CompUnit::RepositoryRegistry.use-repository(CompUnit::Repository::FileSystem.new(prefix => copy-of($folder)));
    require ::($module);
    my &try-it = ::("{$module}::EXPORT::ALL").WHO{"&$routine"};
    print to-json({ answers => %question<many>.map({ answer-to(&try-it, $_) }).Array }, :!pretty);
}

sub answer-to(&try-it, @inputs) {
    my $result = try as-data(try-it(|@inputs));
    return { :$result } unless $!;
    { error => $!.?code // 'ADAPTER_FAILED', message => $!.message };
}

sub as-data($answer) {
    return $answer unless $answer ~~ Positional | Seq;
    $answer.map({ $_ ~~ Positional | Seq ?? .Array !! $_ }).Array;
}

#| Raku compiles beside the code, and the project's folder is read-only here.
sub copy-of(Str $folder --> Str) {
    my $copy = $*TMPDIR.add("srcpans-code-$*PID");
    copy-into($folder.IO, $copy);
    $copy.Str;
}

sub copy-into(IO::Path $from, IO::Path $to) {
    $to.mkdir;
    for $from.dir.grep({ not .basename.starts-with('.') }) {
        .d ?? copy-into($_, $to.add(.basename)) !! .copy($to.add(.basename));
    }
}
