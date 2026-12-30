# Copyright Nige Ltd. Author: Nigel Hamilton.
# Turns a decision to try something into a candidate: the exact files that
# would change, laid out where they can be tested.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Project;
use SRCPANS::Project::Intent;
use SRCPANS::Provider::Adapter;
use SRCPANS::Provider::Artefact;
use SRCPANS::Change::Workspace;
use SRCPANS::Rights;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Prepare;

#| The candidate a plan describes.
sub prepare-plan($project, %plan, Bool :$offline --> Hash) is export {
    my %picture = $project.picture(promise => %plan<promise><consumer>);
    stop-with('STALE_REVIEW', phrase('change.the-project-changed-since')) unless canonical(%picture) eq canonical(%plan<base>);

    my %provider = selected-provider(%plan);
    check-permission('run', { title => %provider<title>, id => %provider<id>, rights => %plan<rights> }, $project.policy);
    keep-artefact(%( |%provider, rights => %plan<rights> ), $project.policy, :$offline);
    lay-out-candidate($project, %plan, %provider);
}

sub selected-provider(%plan --> Hash) {
    my %s = %plan<selected>;
    %(
        id => %s<provider>,
        |(%s<title package version language adapter adapter_identity kind artefact file module routine digest>:p).grep(*.value.defined),
    );
}

#| Write the proposed lock and manifest, and any code of the project's own.
sub lay-out-candidate($project, %plan, %provider, :%code = {} --> Hash) is export {
    my $name     = %plan<binding>;
    my %binding  = recipe => %plan<contract><id>, release => %plan<release>, contract => %plan<contract>, promise => %plan<promise>,
                   :%provider, rights => %plan<rights>, catalogue_revision => %plan<catalogue_revision>,
                   |(replaced => $_ with %plan<replaced>);
    my %lock     = $project.lock;
    my %manifest = $project.manifest;
    %lock<bindings>{$name}       = %binding;
    %manifest<operations>{$name} = { recipe => %plan<recipe>, promise => %plan<promise><consumer>, for => %plan<target> };

    my %files = 'srcpans.lock' => pretty-json(%lock) ~ "\n", 'srcpans.json' => pretty-json(%manifest) ~ "\n", |%code;
    keep-candidate($project, $name, %files, %binding, %plan);
}

sub keep-candidate($project, Str $name, %files, %binding, %plan --> Hash) is export {
    my $work = SRCPANS::Change::Workspace.for-operation($project, $name);
    $work.forget(<evidence change>);
    $work.lay-out(%files);
    $work.keep('candidate', {
        schema => 'srcpans.candidate/1', binding => $name, plan => %plan<id> // Nil, proposed => %binding,
        previous => $project.binding($name) // Nil, base => $project.picture(promise => %binding<promise><consumer>),
        files => %files.map({ .key => digest-of-text(.value) }).hash, contents => %files,
    });
}

#| The candidate being worked on for an operation.
sub current-candidate($project, Str $name) is export {
    my $work = SRCPANS::Change::Workspace.for-operation($project, $name);
    my $kept = $work.kept('candidate')
        // stop-with('UNKNOWN_CHANGE', phrase('change.nothing-is-prepared-for-start', :$name));
    $work, $kept;
}
