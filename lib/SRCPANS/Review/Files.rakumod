# Copyright Nige Ltd. Author: Nigel Hamilton.
# The files of a project, read and never run.  It stays inside the project,
# follows no links, passes over what was installed or built, and stops at a
# limit it owns up to.
use v6.d;
use SRCPANS::Settings;

unit class SRCPANS::Review::Files;

has IO::Path $.folder is required;
has Int $.read = 0;
has Int $.passed-over = 0;               # too large, or not text
has Bool $.stopped-early = False;
has @!found;
has Bool $!looked = False;

#| Every file with one of these endings, as its name in the project and its text.
method texts(@endings --> List) {
    self!look unless $!looked;
    @!found.grep({ .extension.lc eq any(@endings) }).map({ self!text-of($_) }).grep(*.defined).List;
}

method !text-of(IO::Path $file) {
    if $file.s > REVIEW-LARGEST-FILE { $!passed-over++; return Nil }
    my $text = try $file.slurp;
    without $text { $!passed-over++; return Nil }
    $!read++;
    %( name => $file.relative($!folder), :$text );
}

method !look() {
    $!looked = True;
    my @left = $!folder;
    while @left {
        my $here = @left.shift;
        for (try $here.dir.sort(*.basename)) // () -> $each {
            next if $each.l or $each.basename eq any(REVIEW-PASSES-OVER);
            if $each.d { @left.push($each); next }
            if @!found >= REVIEW-MOST-FILES { $!stopped-early = True; return }
            @!found.push($each);
        }
    }
}
