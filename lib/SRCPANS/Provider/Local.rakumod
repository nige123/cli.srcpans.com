# Copyright Nige Ltd. Author: Nigel Hamilton.
# A provider the team owns: readable Raku or Python in the project's own
# repository.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Provider::Local;

#| The routine a project keeps for itself, once its bytes are the ones
#| that were reviewed.
sub local-routine(%provider, IO::Path $project --> Callable) is export {
    my $file = file-in-project($project, %provider<file>);
    return exported-routine($project.add('lib'), %provider<module>, %provider<routine>) if is-as-approved($file, %provider);
    stop-with('PROVIDER_CHANGED', phrase('provider.is-not-the-code', file => %provider<file>));
}

sub is-as-approved(IO::Path $file, %provider --> Bool) {
    return False unless $file.f;
    digest-of-file($file) eq %provider<digest>;
}

sub exported-routine(IO::Path $folder, Str $module, Str $routine --> Callable) {
    CompUnit::RepositoryRegistry.use-repository(CompUnit::Repository::FileSystem.new(prefix => $folder.Str));
    require ::($module);
    ::("{$module}::EXPORT::ALL").WHO{"&$routine"}
        // stop-with('ADAPTER_FAILED', phrase('provider.does-not-export', :$module, :$routine));
}

#| The same for Python, as text for the worker.  It is never run in this
#| process, and only ever as the bytes that were reviewed.
sub local-python(%provider, IO::Path $project --> Hash) is export {
    my $file = file-in-project($project, %provider<file>);
    stop-with('PROVIDER_CHANGED', phrase('provider.is-not-the-code', file => %provider<file>)) unless is-as-approved($file, %provider);
    my $name = %provider<routine>;
    stop-with('INVALID_DOCUMENT', phrase('provider.is-not-a-python-name', :$name)) unless $name ~~ / ^ <[A..Z a..z _]> <[A..Z a..z 0..9 _]>* $ /;
    %( $name => $file.slurp ~ "\n\nrun = $name\n" );
}

#| A path the project names stays inside the project.
sub file-in-project(IO::Path $project, Str $relative --> IO::Path) is export {
    my $file = $project.add($relative).cleanup;
    my $outside = $relative.starts-with('/') || so $relative.split('/').first('..');
    stop-with('INVALID_DOCUMENT', phrase('provider.is-outside-the-project', :$relative)) if $outside;
    $file;
}
