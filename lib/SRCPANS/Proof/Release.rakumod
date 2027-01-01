# Copyright Nige Ltd. Author: Nigel Hamilton.
# What exactly was made, written down so that it can be signed: the software
# that runs, where it came from, what may be done with it, and the recipe
# that puts them together for one language.  Each is a file named by its own
# digest, and each names the ones it is made of.
use v6.d;
use SRCPANS::Failure;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Provider::Adapter;
use SRCPANS::Provider::Runtime;
use SRCPANS::Provider::Worker;
use SRCPANS::Signing::Publisher;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Proof::Release;

my constant %ASKING-ITS-VERSION = %(
    python => ('python3', '-I', '-c', 'import platform; print(platform.python_version())'),
    perl   => ('perl', '-e', 'printf "%vd", $^V'),
    javascript => ('node', '-p', 'process.versions.node'),
);

#| The bytes a record is signed as.
sub record-bytes(%record --> Blob) is export { (pretty-json(%record) ~ "\n").encode }

#| Which runtime, of which version, on which kind of machine.  A language by
#| itself says too little to hang a check on.
sub runtime-here(Str $language --> Hash) is export {
    my $version = $language eq 'raku' ?? raku-in-use() !! asked-its-version($language);
    %( :$language, :$version, platform => "{$*KERNEL.name}-{$*KERNEL.arch}" );
}

sub asked-its-version(Str $language --> Str) {
    my %ended = run-bounded(%ASKING-ITS-VERSION{$language}.Array, '', seconds => 20);
    stop-with('RUNTIME_MISSING', phrase('provider.this-operation-runs-on-which', :$language), runtime => $language) if %ended<exit>;
    %ended<out>.trim;
}

sub target-in-words(%runtime --> Str) is export { %runtime<language version platform>.join('-').lc }

#| The software an operation runs, down to the bytes that join it on.
sub provider-record(%provider --> Hash) is export {
    my %runtime = runtime-here(%provider<language>);
    %(
        schema           => 'srcpans.provider-manifest/1',
        id               => %provider<id>,
        version          => %provider<version>,
        package          => %provider<package>,
        :%runtime,
        adapter          => %provider<adapter>,
        adapter_identity => adapter-identity(%provider<adapter>),
        adapter_files    => adapter-files(%provider<adapter>).Array,
        |(artefact => $_ with %provider<artefact>),
        |(source => %( path => %provider<file>, sha256 => %provider<digest>, symbol => %provider<routine> ) if %provider<digest>),
        dependencies     => (%provider<dependencies> // []).Array,
    );
}

#| The files that carry a question to the software and its answer back.
sub adapter-files(Str $adapter --> List) {
    my $language = adapter-named($adapter)<language>;
    my $file     = worker-file($language);
    (%( path => "workers/{$file.basename}", bytes => $file.s, sha256 => digest-of-file($file) ),);
}

#| Where it came from, and what is known of who published it.  A name and a
#| digest are not who published it.  A translation has no publisher but us.
sub lineage-record(%provider, :$trust! --> Hash) is export {
    my $origin    = %provider<origin>;
    my $published = (%provider<artefact>.defined and not $origin.defined);
    %(
        schema    => 'srcpans.lineage/1',
        relation  => ($origin.defined ?? 'translation' !! (%provider<kind> // '') eq 'local' ?? 'uncertain' !! %provider<artefact> ?? 'unchanged' !! 'native'),
        upstream  => %( package => %provider<package>, version => %provider<version>, |(distribution_sha256 => .<sha256>, unpacked_sha256 => .<tree_sha256> with %provider<artefact>) ),
        publisher => ($published ?? publisher-of-kept(%provider, :$trust) !! %( finding => 'absent', why => phrase('signing.no-publisher') )),
        |(:$origin with $origin),
    );
}

#| One recipe in one language.  It carries the promise by reference and
#| everything else by digest.
sub release-record($catalogue, %recipe, Str $target, %digests, @promises --> Hash) is export {
    my $contract = $catalogue.ingredient(%recipe<ingredient>)<contract>;
    %(
        schema             => 'srcpans.release-manifest/1',
        recipe             => %recipe<slug>,
        version            => %recipe<release>,
        selector           => $catalogue.contract-of(%recipe).selector,
        :$target,
        contract_sha256    => digest-of($contract),
        iz4_sha256         => %recipe<promise><sha256>,
        promises           => @promises.Array,
        suite_sha256       => digest-of(%recipe<cases>),
        catalogue_revision => $catalogue.revision,
        gaps               => (%recipe<gaps> // []).Array,
        |%digests,
    );
}

#| What a project has in use, tied to one state of its files.
sub consumer-record($project, Str $name, %binding, *%more --> Hash) is export {
    %(
        schema         => 'srcpans.consumer-manifest/1',
        operation      => $name,
        revision       => $project.head,
        binding_sha256 => digest-of(%binding),
        lock_sha256    => digest-of-file($project.lock-file),
        files_sha256   => digest-of-text($project.files.map({ "$_\0{digest-of-file($project.folder.add($_))}\n" }).join),
        |%more,
    );
}
