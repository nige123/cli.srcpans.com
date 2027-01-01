# Copyright Nige Ltd. Author: Nigel Hamilton.
# In English: signed evidence on its way to an organisation's own registry.
use v6.d;

unit module SRCPANS::Words::EN::Sending;

my constant %SENTENCES = %(
    'would-go'           => '{count} signed statements would go to {destination}. Nothing was sent.',
    'not-what-was-shown' => 'this is not what you were shown, so nothing was sent. Look again, and agree to what it says now.',
    'nothing-waits'      => 'nothing is waiting to be sent',
    'received'           => '{count} signed statements arrived at {destination}. Arriving is not being checked.',
    'some-wait'          => '{waiting} still wait: {why}',
    'some-refused'       => '{refused} were turned away: {why}',
    'stopped'            => '{count} that had not gone will not go',
    'in-line'            => '{waiting} wait to go, {received} arrived, {refused} were turned away and {stopped} were stopped',
    'other-receipt'      => 'the registry’s receipt is for something else',
    'fetched'            => '{new} new signed statements about {promise} are kept here. Nobody new is trusted because of it.',
    'fetched-none'       => 'the registry has nothing new about {promise}',
    'altered'            => 'the registry gave something other than what it listed, so nothing was kept',
    'record-goes'        => 'the statement and {count} records',
    'only-statement'     => 'the statement alone',
);

sub sending-in-english(--> Hash) is export { %SENTENCES }
