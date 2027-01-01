# Copyright Nige Ltd. Author: Nigel Hamilton.
# srcpans: use a good operation from any language under a name of your own,
# and keep hold of what runs and why.
#
#   use srcpans;
#   my &pages = mixin 'page-results', :iz4<every-result.srcpans.com>;
#   my @pages = pages(@ids, 3);
#
# Everything here is local: no network, no prompt, no AI, no installing.
use v6.d;
use SRCPANS::Binding;
use SRCPANS::Failure;

unit module srcpans:ver<0.6.0>:auth<zef:nige123>:api<1>;

#| The approved operation behind a local name.  The name stays while the
#| provider changes.  It fails with an X::SRCPANS, whose .code is stable.
sub mixin(Str:D $name, Str:D :$iz4!, IO() :$project = project-folder(), :%effects --> Callable:D) is export {
    bind-operation($name, :$iz4, :$project, :%effects);
}

#| The nearest folder with a lock, looking up from here; SRCPANS_PROJECT
#| names one outright.
sub project-folder(--> IO::Path) {
    return $_.IO with %*ENV<SRCPANS_PROJECT>;
    my $here = $*CWD.absolute.IO;
    loop {
        return $here if $here.add('srcpans.lock').f;
        last if $here.parent eq $here;
        $here = $here.parent;
    }
    $*CWD.absolute.IO;
}
