# Copyright Nige Ltd. Author: Nigel Hamilton.
# Tries one local Raku routine that nobody has approved yet, in the sandbox.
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
    my $result = try try-it(|@inputs).map({ $_ ~~ Positional | Seq ?? .Array !! $_ }).Array;
    $! ?? { error => 'ADAPTER_FAILED', message => $!.message } !! { :$result };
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
