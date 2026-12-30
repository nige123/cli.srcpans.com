# Copyright Nige Ltd. Author: Nigel Hamilton.
# Which srcpans the tests run: this checkout, or the compiled file named by
# SRCPANS_TEST_BIN. The same tests then check the very file people download.
use v6.d;

unit module Command;

sub srcpans-command(IO::Path $repo --> List) is export {
    return (%*ENV<SRCPANS_TEST_BIN>,) if %*ENV<SRCPANS_TEST_BIN>;
    ('raku', $repo.add('bin/srcpans').Str);
}
