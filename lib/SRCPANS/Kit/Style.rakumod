# Copyright Nige Ltd. Author: Nigel Hamilton.
# The rules our code is written by are a skill with a home of its own, so no
# copy of them is kept here: only which revision was used, as a digest.  When
# the skill is not on this machine that is said, and nobody claims its rules
# were followed.
use v6.d;
use SRCPANS::Document;
use SRCPANS::Home;
use SRCPANS::Settings;
use SRCPANS::Words::Dictionary;

unit module SRCPANS::Kit::Style;

#| The skill as it is here now: { standing, skill, folder, digest, commit },
#| or { standing => 'not-resolved', why }.
sub style-here(--> Hash) is export {
    my $folder = style-folder();
    return %( standing => 'not-resolved', skill => STYLE-SKILL, why => phrase('kit.no-style', skill => STYLE-SKILL) ) unless $folder.add('SKILL.md').f;
    %(
        standing => 'resolved', skill => STYLE-SKILL, folder => ~$folder.resolve, digest => digest-of-folder($folder.resolve),
        |(commit => $_ with commit-of($folder.resolve)),
    );
}

sub style-folder(--> IO::Path) {
    (%*ENV<SRCPANS_STYLE> // $*HOME.add(".claude/skills/{STYLE-SKILL}")).IO;
}

#| One digest for every file of it, by name, so that a template changed is a
#| skill changed.
sub digest-of-folder(IO::Path $folder --> Str) is export {
    my @files = files-to-read-in($folder).map({ .relative($folder) => $_ }).sort(*.key);
    digest-of-text(@files.map({ "{.key}\0{digest-of-file(.value)}\n" }).join);
}

sub files-to-read-in(IO::Path $folder --> List) {
    $folder.dir.grep({ not .basename.starts-with('.') }).map({ .d ?? |files-to-read-in($_) !! $_ }).List;
}

#| The last commit that changed it.  Edits nobody has committed have none.
sub commit-of(IO::Path $folder) {
    my $changed = said-by-git($folder, 'status', '--porcelain', '--', '.') // return Nil;
    return Nil if $changed;
    said-by-git($folder, 'log', '-1', '--format=%H', '--', '.') || Nil;
}

sub said-by-git(IO::Path $folder, *@words) {
    my $ran  = try run('git', '-C', ~$folder, |@words, :out, :err) // return Nil;
    my $said = $ran.out.slurp(:close).trim;
    $ran.err.slurp(:close);
    $ran.exitcode == 0 ?? $said !! Nil;
}

#| What a record may say of the style: followed only when somebody other than
#| the writer read that exact code beside that exact skill and passed it.
sub style-claim(%review --> Hash) is export {
    return %( standing => 'not-claimed', skill => STYLE-SKILL, why => phrase('kit.style-not-read') ) unless %review and %review<outcome> eq 'passed';
    %( standing => 'followed', |(%review<style><skill digest commit>:p).grep(*.value.defined).hash, why => phrase('kit.style-read', by => %review<by><words>) );
}
