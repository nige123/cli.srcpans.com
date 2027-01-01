# Copyright Nige Ltd. Author: Nigel Hamilton.
# Bringing one operation home: readable code in the project's own
# repository, in place of a package.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Project::Intent;
use SRCPANS::Change::Origin;
use SRCPANS::Change::Prepare;
use SRCPANS::Contract;
use SRCPANS::Provider::Adapter;
use SRCPANS::Provider::Local;
use SRCPANS::Rights;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Change::Inhouse;

#| How each language a project can keep for itself lays a file out.
my constant %HOMES = %(
    raku   => { ending => '.rakumod', between => '::', adapter => 'raku-local'   },
    python => { ending => '.py',      between => '.',  adapter => 'python-local' },
);

sub can-come-home(Str $language --> Bool) is export { %HOMES{$language}:exists }

#| Propose code of the project's own for an operation it already uses.
#|   source  code somebody wrote for this; without it, a reviewed native way
#|   origin  the function in somebody's repository that it was made from
sub bring-home($project, $catalogue, Str $name, Str :$language = 'raku', Str :$module, Str :$source, :$origin --> Hash) is export {
    my $binding  = $project.binding($name) // stop-with('UNKNOWN_BINDING', phrase('change.is-not-in-use', :$name));

    stop-with('INVALID_ARGUMENT', phrase('change.python-needs-a-candidate')) if $language ne 'raku' and not $source;
    my %lives  = %HOMES{$language};
    my $home   = $module // default-module($name, $language);
    my %native = $source ?? {} !! native-way($catalogue, $binding);
    my $text   = $origin ?? with-credit($source, $origin, $binding<rights>) !! $source // written-out(%native, $home, $name);
    my $file   = "lib/{$home.subst(%lives<between>, '/', :g)}%lives<ending>";
    my %provider = id => 'local', title => phrase('change.this-project-own', :$home), package => $file, version => digest-of-text($text).substr(0, 12), :$language,
                   adapter => %lives<adapter>, adapter_identity => adapter-identity(%lives<adapter>), kind => 'local',
                   :$file, module => $home, routine => routine-name($text, $name, $language), digest => digest-of-text($text), |(origin => where-from($_) with $origin);
    lay-out-candidate($project, plan-from($project, $name, $binding, %native, adapts => $origin.defined, :$language), %provider, code => { $file => $text });
}

#| Raku that already does this, reviewed and with a source to start from.
sub native-way($catalogue, %binding --> Hash) {
    my %recipe = $catalogue.wanted-recipe(%binding<recipe>);
    my @ids    = (%recipe<targets><raku> // []).list;
    @ids.map({ $catalogue.provider($_) }).first(*<template>)
        // stop-with('NO_TARGET_MIX', phrase('change.there-is-no-reviewed-raku', recipe => %binding<recipe>), target => 'raku');
}

#| The template is srcpans' own code, under its licence; what it calls belongs
#| to somebody else.  Both are named at the top of the file.
sub written-out(%native, Str $module, Str $name --> Str) {
    %native<template>.subst('%MODULE%', $module).subst('%ROUTINE%', $name)
        .subst('%CREDIT%', "Uses {%native<title>}: {%native<source_url>}\n# {phrase('change.adapted-from-srcpans')}");
}

sub default-module(Str $name, Str $language --> Str) {
    return "local.{$name.subst('-', '_', :g)}" if $language eq 'python';
    'Local::' ~ $name.split('-').map(*.tc).join;
}

#| The exported routine a person called it, or the operation's own name.
sub routine-name(Str $text, Str $name, Str $language --> Str) {
    return ($text ~~ / ^^ 'def ' (<[\w]>+) / ?? ~$0 !! $name.subst('-', '_', :g)) if $language eq 'python';
    $text ~~ / ^^ \h* [our \h+]? sub \h+ (<[\w-]>+) .*? 'is export' / ?? ~$0 !! $name;
}

#| The project's own work carries its own rights; adapted work keeps the
#| terms and notice of what it came from.
sub plan-from($project, Str $name, %binding, %native, Bool :$adapts, Str :$language = 'raku' --> Hash) {
    my %intent  = governing-intent($project.folder);
    my $promise = promise-named(%intent, %binding<promise><consumer>) // stop-with(
        'PROMISE_REQUIRED',
        phrase('change.is-no-longer-one', consumer => %binding<promise><consumer>),
    );
    my %rights  = $adapts ?? %binding<rights> !! rights-to-ours(%native) // own-rights(%binding<rights>);
    %(
        binding => $name,
        contract => %binding<contract>, release => %binding<release>, recipe => SRCPANS::Contract.from-record(%binding<contract>).selector,
        target => $language, promise => %( |%binding<promise>, consumer_digest => $promise<digest> ), :%rights, catalogue_revision => %binding<catalogue_revision>,
        replaced => what-it-replaces(%binding),
    );
}

#| Remembered, so an alert about the original still reaches whoever owns the
#| code that took its place.
sub what-it-replaces(%binding) {
    return %binding<replaced> if %binding<provider><kind> eq 'local';
    %binding<provider><id title package version language>:p.grep(*.value.defined).hash;
}

#| The notices of the software called, and of srcpans for the lines around it.
sub rights-to-ours(%native) {
    my %rights = %native<rights> // return Nil;
    %( |%rights, notice => "{%rights<notice>} {phrase('change.adapted-from-srcpans')}" );
}

sub own-rights(%like --> Hash) {
    %( licence => phrase('change.the-project-own'), licence_url => phrase('change.see-the-project'), notice => phrase('change.written-for-this-project-nothing'),
       basis => phrase('change.declared-when-the-candidate'), actions => %like<actions>.keys.map({ $_ => 'allowed' }).hash );
}
