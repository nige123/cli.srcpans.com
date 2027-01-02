# Copyright Nige Ltd. Author: Nigel Hamilton.
# Where each part's sentences are kept.  A part is read the first time it
# speaks, so a command loads the words it says and no others.  Each module is
# named in full, because a compiled srcpans carries only what it can see named.
use v6.d;

unit module SRCPANS::Words::Catalogues;

constant PARTS is export = <actions agent arguments catalogue change checks contribution discovery kit origin port project proof provider registry review screens signing update>;

#| The sentences of a part, by key; none where there is no such part.
sub sentences-of(Str $part --> Hash) is export {
    given $part {
        when 'actions'   { require SRCPANS::Words::EN::Actions <&actions-in-english>; actions-in-english() }
        when 'agent'     { require SRCPANS::Words::EN::Agent <&agent-in-english>; agent-in-english() }
        when 'arguments' { require SRCPANS::Words::EN::Arguments <&arguments-in-english>; arguments-in-english() }
        when 'catalogue' { require SRCPANS::Words::EN::Catalogue <&catalogue-in-english>; catalogue-in-english() }
        when 'change'    { require SRCPANS::Words::EN::Change <&change-in-english>; change-in-english() }
        when 'checks'    { require SRCPANS::Words::EN::Checks <&checks-in-english>; checks-in-english() }
        when 'contribution' { require SRCPANS::Words::EN::Contribution <&contribution-in-english>; contribution-in-english() }
        when 'discovery' { require SRCPANS::Words::EN::Discovery <&discovery-in-english>; discovery-in-english() }
        when 'project'   { require SRCPANS::Words::EN::Project <&project-in-english>; project-in-english() }
        when 'sending'   { require SRCPANS::Words::EN::Sending <&sending-in-english>; sending-in-english() }
        when 'proof'     { require SRCPANS::Words::EN::Proof <&proof-in-english>; proof-in-english() }
        when 'provider'  { require SRCPANS::Words::EN::Provider <&provider-in-english>; provider-in-english() }
        when 'origin'    { require SRCPANS::Words::EN::Origin <&origin-in-english>; origin-in-english() }
        when 'baseline'  { require SRCPANS::Words::EN::Baseline <&baseline-in-english>; baseline-in-english() }
        when 'kit'       { require SRCPANS::Words::EN::Kit <&kit-in-english>; kit-in-english() }
        when 'port'      { require SRCPANS::Words::EN::Port <&port-in-english>; port-in-english() }
        when 'registry'  { require SRCPANS::Words::EN::Registry <&registry-in-english>; registry-in-english() }
        when 'review'    { require SRCPANS::Words::EN::Review <&review-in-english>; review-in-english() }
        when 'screens'   { require SRCPANS::Words::EN::Screens <&screens-in-english>; screens-in-english() }
        when 'signing'   { require SRCPANS::Words::EN::Signing <&signing-in-english>; signing-in-english() }
        when 'update'    { require SRCPANS::Words::EN::Update <&update-in-english>; update-in-english() }
        default          { %() }
    }
}
