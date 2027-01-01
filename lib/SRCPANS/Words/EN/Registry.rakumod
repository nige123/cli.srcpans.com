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
        'registry takes status, propose, take, check, news or usage',
    'offline' =>
        'registry has to ask your registry, and --offline says not to',
    'connected' =>
        'connected to {organisation}, as {name}',
    'no-policy' =>
        'an organisation with no policy yet',
    'not-tested-in' =>
        '{slug} has no tested way to work in {target}, so there is nothing to put to anybody',
    'only-raku-is-shared' =>
        'only code in Raku can be shared this way yet, and {name} is not',
    'not-alone' =>
        'it calls {module}, which is this project’s own too, so it cannot be shared by itself',
    'no-evidence' =>
        'the checks {name} passed are not kept on this machine. Run it where it was accepted.',
    'not-what-was-approved' =>
        'what the registry sent is not what was approved, so none of it was used',
    'has-no-files' =>
        'that release is a package, not code to bring in: srcpans plan {recipe}',
    'another-promise' =>
        'it keeps another version of the promise than the recipe here does. Run srcpans refresh, then look again.',
    'not-in-lib' =>
        '{file} is not a place srcpans puts code',
    'already-a-file' =>
        '{file} is here already and is not the same. Nothing was written over it.',
    'which-release' =>
        'Say which release, by its 64 characters. srcpans find names it.',
    'shared-title' =>
        '{title} (our own, approved)',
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
    'news-affects' =>
        'news is known to affect {count} in use here: {which}',
    'news-to-weigh' =>
        '{count} pieces of news may matter here, and a person has to say: {which}',
    'not-watched' =>
        'there is no news, but nobody is watching {count} of the packages behind this: {which}',
    'no-news' =>
        'there is no news about anything in use here, and all of it is watched',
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
