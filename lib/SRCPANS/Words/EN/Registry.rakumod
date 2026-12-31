# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: an organisation's own private registry.
use v6.d;

unit module SRCPANS::Words::EN::Registry;

my constant %SENTENCES = %(
    'none-is-set' =>
        'No registry is set. Put its address in SRCPANS_REGISTRY, and your key in SRCPANS_REGISTRY_KEY.',
    'needs-https' =>
        '{address} is not an address a key can be sent to. It has to begin https://',
    'no-key' =>
        'There is no key for the registry. Put it in SRCPANS_REGISTRY_KEY, or in ~/.config/srcpans/registry-key, readable by you alone.',
    'not-reached' =>
        'The registry at {address} gave no answer that could be read, so nothing is known from it.',
    'said-no' =>
        'The registry said no: {message}',
    'what-it-takes' =>
        'registry takes status, propose, check or usage',
    'offline' =>
        'registry has to ask your registry, and --offline says not to',
    'connected' =>
        'connected to {organisation}, as {name}',
    'no-policy' =>
        'an organisation with no policy yet',
    'not-tested-in' =>
        '{slug} has no tested way to work in {target}, so there is nothing to put to anybody',
    'proposed' =>
        '{title} waits for a person to approve it',
    'already-here' =>
        '{title} was there already',
    'nobody-proposed-it' =>
        'nobody has put this to your organisation',
    'approved' =>
        'approved',
    'deprecated' =>
        'approved, but not for new work',
    'revoked' =>
        'your organisation revoked it',
    'held' =>
        'the policy holds it: {why}',
    'waiting' =>
        'it is {standing}, and needs a person',
    'met' =>
        'all {count} in use are approved here',
    'nothing-in-use' =>
        'nothing from srcpans is in use here, so there is nothing to check',
    'not-met' =>
        '{count} of {all} in use not approved here: {which}',
    'would-send' =>
        'this is all that would be sent, and nothing has been',
    'sent' =>
        'your registry has it, as {counts_as}',
    'a-comparison-is' =>
        '--compared says how your promise compares: exact, stronger, subset, incompatible or unconfirmed; or NAME=exact,OTHER=subset',
    'not-asked' =>
        'your registry gave no answer, so this does not say what is approved there',
);

sub registry-in-english(--> Hash) is export { %SENTENCES }
