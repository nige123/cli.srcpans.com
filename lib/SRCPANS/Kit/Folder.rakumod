# Copyright Nige Ltd. Author: Nigel Hamilton.
# A kit: one recipe in one language as a folder that stands alone.  Its
# provenance.json says where every part came from and lists every other file
# by digest, and a signed release names the digest of that.  So changing
# anything, or saying otherwise of it, leaves the signature behind.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Kit::Authorship;
use SRCPANS::Kit::Papers;
use SRCPANS::Kit::Source;
use SRCPANS::Kit::Style;
use SRCPANS::Settings;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Kit::Folder;

constant PROVENANCE is export = 'provenance.json';
constant EVIDENCE   is export = 'evidence';          # where its signatures go, beside what they are about

#| The stable address of exactly this release of a recipe.
sub recipe-address(%recipe, Str $target --> Str) is export { "{SITE}/recipes/%recipe<slug>/$target/%recipe<release>" }

#| Everything in a kit: path => text.  What nobody has settled is in the
#| provenance and at the top of the README, as a draft.
sub kit-for($catalogue, %recipe, Str $target --> Hash) is export {
    my %provider  = own-way($catalogue, %recipe, $target);
    my %made      = authorship-of($catalogue, %provider);
    my @draft     = left-to-settle($catalogue, %recipe, %provider, $target);
    my %kit       = what-goes-in($catalogue, %recipe, %provider, %made, $target, @draft);
    my $above     = "{%kit<name>} {%kit<version>}. {phrase('kit.cooked', url => %kit<url>)}\nSPDX-License-Identifier: {%kit<licence>}";
    %kit<code>    = code-files(our-code-in(%provider), :$above);
    my %files     = |%kit<code>, |papers-for(%kit);
    %files{PROVENANCE} = pretty-json(provenance-of($catalogue, %recipe, %provider, %made, %kit, %files)) ~ "\n";
    %files;
}

#| The way that is code srcpans carries in that very language.  A package has
#| a home of its own, and is better had from there.
sub own-way($catalogue, %recipe, Str $target --> Hash) is export {
    my @ours = (%recipe<targets>{$target} // []).map({ $catalogue.provider($_) }).grep({ .<language> eq $target and our-code-in($_) });
    @ours[0] // stop-with('NO_TARGET_MIX', phrase('kit.not-our-code', title => %recipe<title>, :$target), :$target);
}

sub has-own-way($catalogue, %recipe, Str $target --> Bool) is export {
    so (%recipe<targets>{$target} // []).map({ $catalogue.provider($_) }).first({ .<language> eq $target and our-code-in($_) });
}

sub what-goes-in($catalogue, %recipe, %provider, %made, Str $target, @draft --> Hash) {
    my $is-theirs = %made<origin>.defined;
    %(
        name      => %recipe<slug>, version => %recipe<release>, language => $target, |(%recipe<title problem example gaps promise>:p),
        routine   => routine-called(%recipe<slug>, $target),
        url       => recipe-address(%recipe, $target),
        licence   => (%made ?? licence-of-code(%provider, %made) !! %provider<rights><licence>),
        notice    => ($is-theirs ?? %provider<rights><notice> !! ''),
        origin    => %made<origin>,
        authors   => ($is-theirs ?? %provider<authors> !! (%made<contributions><people> // []).map(*<name>).Array),
        holders   => (%made<copyright><standing> // '') eq 'resolved' ?? (%made<copyright><holders> // []).Array !! [],
        inputs    => $catalogue.ingredient(%recipe<ingredient>)<contract><inputs>,
        cases     => %recipe<cases><cases>,
        intent    => intent-of(%recipe),
        draft     => @draft.Array,
        elsewhere => %recipe<targets>.keys.grep({ $_ ne $target and has-own-way($catalogue, %recipe, $_) }).sort.map({ %LANGUAGE-NAMES{$_} // $_ }).Array,
    );
}

#| The recipe's IZ4 as it stands in the catalogue, foundation and all.
sub intent-of(%recipe --> Str) is export {
    my %kept = read-json-file(%?RESOURCES<intents.json>.IO);
    my $text = (%kept<intents>{%recipe<slug>} // stop-with('IZ4_INVALID', phrase('kit.no-intent', slug => %recipe<slug>))) ~ %kept<foundation>;
    stop-with('IZ4_INVALID', phrase('kit.no-intent', slug => %recipe<slug>)) if digest-of-text($text) ne %recipe<promise><sha256>;
    $text;
}

# ---- Where it came from, and what it is made of

sub provenance-of($catalogue, %recipe, %provider, %made, %kit, %files --> Hash) {
    my %review = review-of($catalogue, %provider);
    %(
        schema        => 'srcpans.provenance/1',
        standing      => (%kit<draft> ?? 'draft' !! 'ready'),
        unsettled     => %kit<draft>,
        recipe        => %( name => %recipe<slug>, version => %recipe<release>, target => %kit<language>, url => %kit<url>, catalogue_revision => $catalogue.revision ),
        relation      => %made<relation> // 'unknown',
        origins       => (%made<origin> ?? [%( |%made<origin>, authors => %provider<authors>, licence => %provider<rights><licence>, licence_url => %provider<rights><licence_url>, notice_sha256 => digest-of-text(%provider<rights><notice>) ),] !! []),
        licence       => licence-in-full(%kit),
        copyright     => %made<copyright> // %( standing => 'unresolved', holders => [], why => phrase('kit.no-record') ),
        portions      => portions-in(%made, %kit, %files),
        method        => %made<method> // phrase('kit.no-record'),
        contributions => %made<contributions> // %( people => [], machines => [] ),
        style         => style-claim(%review),
        review        => (%review ?? %( |(%review<outcome reviewed_on by found>:p).hash ) !! Nil),
        trademark     => %( policy => "{SITE}/trademarks", version => TRADEMARK-POLICY, standing => TRADEMARK-STANDING ),
        verification  => verification-of($catalogue, %recipe, %provider, %kit),
        files         => %files.map({ .key => digest-of-text(.value) }).hash,
    );
}

#| Which files are somebody's work made over, and which were written here.
sub portions-in(%made, %kit, %files --> Array) {
    my @code   = %kit<code>.keys.sort;
    my @theirs = <LICENSE>.grep({ %made<origin> });
    my @around = %files.keys.grep({ $_ eq none(|@code, |@theirs, 'IZ4') and not .starts-with('LICENSES/') }).sort;
    [
        %( files => @code.Array,   made => (%made<relation> // 'unknown') eq 'native' ?? 'new' !! (%made<relation> // 'unknown'), licence => %kit<licence> ),
        %( files => @around.Array, made => 'generated', licence => 'Apache-2.0' ),
        %( files => ['IZ4'],       made => 'new', licence => 'Apache-2.0' ),
    ];
}

#| What was checked, and how to ask whether this copy is the one signed for.
#| The signatures cannot be named in here: they are made over this file.
sub verification-of($catalogue, %recipe, %provider, %kit --> Hash) {
    my %evidence = |($catalogue.way(%recipe, %kit<language>, %provider<id>)<evidence> // {});
    %(
        promise   => %( |(%recipe<promise><id always sha256>:p) ),
        adapter   => %evidence<adapter> // '', suite_sha256 => digest-of(%recipe<cases>),
        checked   => %( |(%evidence<outcome passed failed ran_at environment isolation>:p).grep(*.value.defined) ),
        evidence  => "{EVIDENCE}/", how => 'srcpans release verify FOLDER',
    );
}

# ---- Is this copy the one that was made?

#| How a folder differs from what its provenance lists: { changed, missing,
#| added }, and the digest a signature has to name.
sub examined-kit(IO::Path $folder --> Hash) is export {
    my $file = $folder.add(PROVENANCE);
    my %said = read-json-file($file);
    stop-with('INVALID_DOCUMENT', phrase('kit.not-a-kit', :$folder)) unless (%said<schema> // '') eq 'srcpans.provenance/1' and %said<files> ~~ Associative;
    my %listed = %said<files>;
    my %there  = files-in($folder).map({ .relative($folder) => $_ });
    %(
        provenance => %said,
        digest     => digest-of-file($file),
        changed    => %listed.keys.grep({ %there{$_} and is-not(%there{$_}, ~%listed{$_}) }).sort.Array,
        missing    => %listed.keys.grep({ not %there{$_} }).sort.Array,
        added      => %there.keys.grep({ not %listed{$_} and $_ ne PROVENANCE }).sort.Array,
    );
}

sub is-not(IO::Path $file, Str $digest --> Bool) { $file.l or digest-of-file($file) ne $digest }

#| Everything in it but the signatures and Git's own folder.
sub files-in(IO::Path $folder, Bool :$top = True --> List) {
    my @here = $folder.dir.grep({ not ($top and .basename eq any(EVIDENCE, '.git')) });
    @here.map({ .d && !.l ?? |files-in($_, :!top) !! $_ }).List;
}

sub is-a-kit(IO::Path $folder --> Bool) is export { $folder.add(PROVENANCE).f }
