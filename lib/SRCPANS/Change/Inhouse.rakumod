# Copyright Nige Ltd. Author: Nigel Hamilton.
# Bringing one operation home: readable Raku in the project's own
# repository, in place of a package.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Project::Intent;
use SRCPANS::Change::Prepare;
use SRCPANS::Contract;
use SRCPANS::Provider::Adapter;
use SRCPANS::Provider::Local;
use SRCPANS::Rights;

unit module SRCPANS::Change::Inhouse;

#| Propose code of the project's own for an operation it already uses.
#|   source  code somebody wrote for this; without it, a reviewed native way
#|   adapts  the code is worked from the upstream source, which needs leave
sub bring-home($project, $catalogue, Str $name, Str :$module, Str :$source, Bool :$adapts --> Hash) is export {
    my $binding  = $project.binding($name) // stop-with('UNKNOWN_BINDING', "$name is not in use here yet. Plan it first.");
    my %upstream = $binding<provider>;
    check-permission('adapt', { title => %upstream<title>, id => %upstream<id>, rights => $binding<rights> }, $project.policy) if $adapts;

    my $home   = $module // default-module($name);
    my %native = $adapts || $source ?? {} !! native-way($catalogue, $binding);
    my $text   = $source // written-out(%native, $home, $name);
    my $file   = "lib/{$home.subst('::', '/', :g)}.rakumod";
    my %provider = id => 'local', title => "$home, this project's own", package => $file, version => digest-of-text($text).substr(0, 12), language => 'raku',
                   adapter => 'raku-local', adapter_identity => adapter-identity('raku-local'), kind => 'local',
                   :$file, module => $home, routine => routine-name($text, $name), digest => digest-of-text($text);
    lay-out-candidate($project, plan-from($project, $name, $binding, %native, :$adapts), %provider, code => { $file => $text });
}

#| Raku that already does this, reviewed and with a source to start from.
sub native-way($catalogue, %binding --> Hash) {
    my %recipe = $catalogue.wanted-recipe(%binding<recipe>);
    my @ids    = (%recipe<targets><raku> // []).list;
    @ids.map({ $catalogue.provider($_) }).first(*<template>)
        // stop-with('NO_TARGET_MIX', "There is no reviewed Raku way to do {%binding<recipe>} yet. Offer one with --candidate FILE.", target => 'raku');
}

sub written-out(%native, Str $module, Str $name --> Str) {
    %native<template>.subst('%MODULE%', $module).subst('%ROUTINE%', $name)
        .subst('%CREDIT%', "Uses {%native<title>}: {%native<source_url>}");
}

sub default-module(Str $name --> Str) { 'Local::' ~ $name.split('-').map(*.tc).join }

#| The exported routine a person called it, or the operation's own name.
sub routine-name(Str $text, Str $name --> Str) {
    $text ~~ / ^^ \h* [our \h+]? sub \h+ (<[\w-]>+) .*? 'is export' / ?? ~$0 !! $name;
}

#| The project's own work carries its own rights; adapted work keeps the
#| terms and notice of what it came from.
sub plan-from($project, Str $name, %binding, %native, Bool :$adapts --> Hash) {
    my %intent  = governing-intent($project.folder);
    my $promise = promise-named(%intent, %binding<promise><consumer>) // stop-with('PROMISE_REQUIRED', "{%binding<promise><consumer>} is no longer one of this project's promises.");
    my %rights  = $adapts ?? %binding<rights> !! %native<rights> // own-rights(%binding<rights>);
    %(
        binding => $name,
        contract => %binding<contract>, release => %binding<release>, recipe => SRCPANS::Contract.from-record(%binding<contract>).selector,
        target => 'raku', promise => %( |%binding<promise>, consumer_digest => $promise<digest> ), :%rights, catalogue_revision => %binding<catalogue_revision>,
        replaced => what-it-replaces(%binding),
    );
}

#| Remembered, so an alert about the original still reaches whoever owns the
#| code that took its place.
sub what-it-replaces(%binding) {
    return %binding<replaced> if %binding<provider><kind> eq 'local';
    %binding<provider><id title package version language>:p.grep(*.value.defined).hash;
}

sub own-rights(%like --> Hash) {
    %( licence => "The project's own", licence_url => 'see the project', notice => "Written for this project. Nothing was copied from the package it replaces, as declared by whoever offered it.",
       basis => 'Declared when the candidate was offered; a reviewer should confirm it.', actions => %like<actions>.keys.map({ $_ => 'allowed' }).hash );
}
