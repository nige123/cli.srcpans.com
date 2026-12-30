# Copyright Nige Ltd. Author: Nigel Hamilton.
# A provider the team owns: readable Raku in the project's own repository.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;

unit module SRCPANS::Provider::Local;

#| The routine a project keeps for itself, once its bytes are the ones
#| that were reviewed.
sub local-routine(%provider, IO::Path $project --> Callable) is export {
    my $file = file-in-project($project, %provider<file>);
    return exported-routine($project.add('lib'), %provider<module>, %provider<routine>) if is-as-approved($file, %provider);
    stop-with('PROVIDER_CHANGED', "{%provider<file>} is not the code that was approved. Review the change, or put the approved code back.");
}

sub is-as-approved(IO::Path $file, %provider --> Bool) {
    return False unless $file.f;
    digest-of-file($file) eq %provider<digest>;
}

sub exported-routine(IO::Path $folder, Str $module, Str $routine --> Callable) {
    CompUnit::RepositoryRegistry.use-repository(CompUnit::Repository::FileSystem.new(prefix => $folder.Str));
    require ::($module);
    ::("{$module}::EXPORT::ALL").WHO{"&$routine"}
        // stop-with('ADAPTER_FAILED', "$module does not export $routine.");
}

#| A path the project names stays inside the project.
sub file-in-project(IO::Path $project, Str $relative --> IO::Path) is export {
    my $file = $project.add($relative).cleanup;
    my $outside = $relative.starts-with('/') || so $relative.split('/').first('..');
    stop-with('INVALID_DOCUMENT', "$relative is outside the project.") if $outside;
    $file;
}
