# Copyright Nige Ltd. Author: Nigel Hamilton.
# A copy of a review fit to give to somebody.  It is made from what may be
# said, never by crossing out what may not: a package is named only if it is
# in srcpans's own public lists.  No file, line, version, project or count of
# places goes in.  It is written here, and nobody is sent it.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Failure;
use SRCPANS::Review::Judge;
use SRCPANS::Review::Known;
use SRCPANS::Words;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Review::Share;

my constant SAID = <advice effort recipe why mind verify page>;

#| What the copy says, as data.
sub shareable(%review, $catalogue --> Hash) is export {
    my $public = public-names($catalogue);
    my @told   = %review<findings>.grep({ .<name> (elem) $public and .<advice> eq any(<reuse adopt keep look>) });
    %(
        schema    => 'srcpans.shared-review/1',
        findings  => @told.map(-> %each { %( package => %each<name>, ecosystem => %each<ecosystem>, |SAID.grep({ %each{$_} }).map({ $_ => %each{$_} }) ) }).map(&without-names).Array,
        kept-back => %review<findings> - @told,
        unknown   => [phrase('review.reading-only')],
        next      => CHECK-FIRST,
    );
}

#| Why a package stays, or which parts of a toolbox are used, is about this
#| project.  The copy has only the reasons that are the same for everybody.
sub without-names(%finding --> Hash) {
    return %( |%finding, why => phrase('review.toolbox-shared') ) if %finding<package> eq any(TOOLBOXES) and %finding<advice> eq 'adopt';
    return %finding unless %finding<advice> eq 'keep';
    %( |%finding, why => phrase(%finding<package> ~~ SENSITIVE ?? 'review.sensitive' !! 'review.it-is-used') );
}

sub public-names($catalogue --> Set) {
    my @leads = $catalogue.capabilities.map({ |(.<leads> // []).map(*<package>) });
    my @ours  = $catalogue.recipes.map({ |.<targets>.values.map(*.Slip) }).unique.map({ $catalogue.provider($_)<package> });
    set |%BUILT-IN.keys, |TOOLBOXES, |%SAME-JOB.values.map(*.Slip), |(|@leads, |@ours).unique.map(&name-in);
}

#| Write it as the file's ending asks.  Somebody's file is never written over.
sub write-copy(%shared, IO::Path $file) is export {
    stop-with('INVALID_ARGUMENT', phrase('review.file-is-there', name => $file.basename)) if $file.e;
    given $file.extension.lc {
        when 'json'         { write-json($file, %shared) }
        when 'md'           { write-whole($file, as-markdown(%shared)) }
        when 'html' | 'htm' { write-whole($file, as-html(%shared)) }
        default             { stop-with('INVALID_ARGUMENT', phrase('review.which-ending')) }
    }
}

sub as-markdown(%shared --> Str) {
    my @parts = %shared<findings>.map(-> %f {
        "## {%f<package>}: {phrase(%ADVICE{%f<advice>})}\n\n%f<why>\n" ~ lines-about(%f).map({ "\n- {.key}: {.value}" }).join ~ "\n"
    });
    ("# {phrase('review.shared-title')}\n", |@parts, "## {phrase('review.not-shown')}\n\n{left-out(%shared)}\n", "## {phrase('review.try-it')}\n\n```sh\nsrcpans deps review\n```\n\n{CHECK-FIRST}\n").join("\n");
}

sub as-html(%shared --> Str) {
    my @parts = %shared<findings>.map(-> %f {
        "<section><h2>{safe(%f<package>)}: {safe(phrase(%ADVICE{%f<advice>}))}</h2><p>{safe(%f<why>)}</p><ul>" ~ lines-about(%f).map({ "<li>{safe(.key)}: {linked(.value)}</li>" }).join ~ '</ul></section>'
    });
    qq:to/PAGE/;
    <!DOCTYPE html>
    <html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="referrer" content="no-referrer">
    <title>{safe(phrase('review.shared-title'))}</title>
    <style>body\{font:1rem/1.5 system-ui,sans-serif;max-width:44rem;margin:2rem auto;padding:0 1rem;color:#2c2733;background:#fbf8ef\}section\{background:#fff;border:1px solid #ddd6c8;border-radius:8px;padding:0 1.25rem;margin:1rem 0\}h2\{font-size:1.15rem\}code\{background:#f3eee1;padding:.1rem .3rem\}</style></head>
    <body><h1>{safe(phrase('review.shared-title'))}</h1>
    {@parts.join("\n")}
    <h2>{safe(phrase('review.not-shown'))}</h2><p>{safe(left-out(%shared))}</p>
    <h2>{safe(phrase('review.try-it'))}</h2><p><code>srcpans deps review</code></p><p>{safe(CHECK-FIRST)}</p></body></html>
    PAGE
}

sub lines-about(%f --> List) {
    (|('Recipe' => %f<recipe> if %f<recipe>), |('Mind' => %f<mind> if %f<mind>), |('Check' => %f<verify> if %f<verify>), |('Read' => %f<page> if %f<page>), 'Size of the job' => %f<effort>).List;
}

sub left-out(%shared --> Str) { phrase('review.left-out', count => %shared<kept-back>) }
sub safe(Str() $text --> Str)  { $text.trans(['&', '<', '>', '"'] => ['&amp;', '&lt;', '&gt;', '&quot;']) }
sub linked(Str() $text --> Str) { $text.starts-with('https://') ?? '<a href="' ~ safe($text) ~ '">' ~ safe($text) ~ '</a>' !! safe($text) }
