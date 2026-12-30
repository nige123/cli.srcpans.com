# Copyright Nige Ltd. Author: Nigel Hamilton.
# Tries one Raku routine in the sandbox: local code nobody has approved yet,
# or a native adapter when srcpans itself is not running on Rakudo.
# It is given the file, the module and the routine; it answers
# each question it is asked, in one run.
use v6.d;
use JSON::Fast;

sub MAIN(Str $folder) {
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
