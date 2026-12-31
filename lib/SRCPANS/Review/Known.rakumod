# Copyright Nige Ltd. Author: Nigel Hamilton.
# What is known about packages before looking at anybody's project: which a
# language now does by itself, which do the same job, and which are best left
# alone.  Read from Node.js 22's own documentation and MDN on 2026-12-31.
use v6.d;

unit module SRCPANS::Review::Known;

my constant NODE = 'https://nodejs.org/docs/latest-v22.x/api/';
my constant MDN  = 'https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/';

#| npm package => what does its work now, since which Node.js, what differs,
#| and where that is written.
constant %BUILT-IN is export = %(
    'abort-controller' => %( instead => 'AbortController',                   since => '15.4',  mind => 'nothing known',                                          page => NODE ~ 'globals.html' ),
    'array-flatten'    => %( instead => 'Array.prototype.flat',              since => '11.0',  mind => 'flat() goes one level deep unless told',                 page => MDN ~ 'Array/flat' ),
    'chalk'            => %( instead => 'util.styleText',                    since => '22.13', mind => 'it has the basic colours, not every one',                page => NODE ~ 'util.html' ),
    'dotenv'           => %( instead => 'node --env-file',                   since => '22.21', mind => 'the file is named as the program starts, not in the code', page => NODE ~ 'cli.html' ),
    'es6-promisify'    => %( instead => 'util.promisify',                    since => '8.0',   mind => 'nothing known',                                          page => NODE ~ 'util.html' ),
    'isarray'          => %( instead => 'Array.isArray',                     since => '4.0',   mind => 'nothing known',                                          page => MDN ~ 'Array/isArray' ),
    'left-pad'         => %( instead => 'String.prototype.padStart',         since => '8.0',   mind => 'nothing known',                                          page => MDN ~ 'String/padStart' ),
    'minimist'         => %( instead => 'util.parseArgs',                    since => '20.0',  mind => 'options are declared first, and values stay text',       page => NODE ~ 'util.html' ),
    'mkdirp'           => %( instead => 'fs.mkdir with recursive',           since => '10.12', mind => 'nothing known',                                          page => NODE ~ 'fs.html' ),
    'node-fetch'       => %( instead => 'fetch',                             since => '21.0',  mind => 'a response body is a web stream, not a Node.js one',     page => NODE ~ 'globals.html' ),
    'object-assign'    => %( instead => 'Object.assign',                     since => '4.0',   mind => 'nothing known',                                          page => MDN ~ 'Object/assign' ),
    'path-is-absolute' => %( instead => 'path.isAbsolute',                   since => '4.0',   mind => 'nothing known',                                          page => NODE ~ 'path.html' ),
    'rimraf'           => %( instead => 'fs.rm with recursive and force',    since => '14.14', mind => 'it takes one path, not a pattern',                       page => NODE ~ 'fs.html' ),
    'strip-ansi'       => %( instead => 'util.stripVTControlCharacters',     since => '16.11', mind => 'nothing known',                                          page => NODE ~ 'util.html' ),
    'url-search-params-polyfill' => %( instead => 'URLSearchParams',         since => '10.0',  mind => 'nothing known',                                          page => NODE ~ 'globals.html' ),
    'uuid'             => %( instead => 'crypto.randomUUID',                 since => '14.17', mind => 'it makes version 4 only',                                page => NODE ~ 'crypto.html', only => <v4> ),
);

#| Parts of the two big toolboxes that JavaScript now has.
constant %TOOLBOX is export = %(
    assign    => 'Object.assign',
    cloneDeep => 'structuredClone, which refuses functions',
    entries   => 'Object.entries',
    flatten   => 'Array.prototype.flat',
    includes  => 'Array.prototype.includes',
    isArray   => 'Array.isArray',
    keys      => 'Object.keys',
    padEnd    => 'String.prototype.padEnd',
    padStart  => 'String.prototype.padStart',
    trim      => 'String.prototype.trim',
    uniq      => '[...new Set(list)]',
    values    => 'Object.values',
);
constant TOOLBOXES is export = <lodash lodash-es underscore>;

#| Packages that do the same job.  Two of a kind in one project is a question.
constant %SAME-JOB is export = %(
    'ask over HTTP'         => <axios got node-fetch request superagent ky>,
    'work with dates'       => <moment dayjs date-fns luxon>,
    'help with collections' => <lodash lodash-es underscore ramda>,
    'make unique IDs'       => <uuid nanoid cuid ulid shortid>,
    'read the command line' => <minimist yargs commander meow arg>,
    'colour the terminal'   => <chalk kleur picocolors colors ansi-colors>,
    'read JSON'             => <JSON::Fast JSON::Tiny JSON::Hjson>,
    'read CSV'              => <Text::CSV CSV::Parser csv-parse papaparse>,
);

#| Work where a fresh mistake costs more than a dependency does.
constant SENSITIVE is export = /:i
    crypt | cipher | bcrypt | argon | scrypt | openssl | 'node-forge' | jose | jwt | jsonwebtoken | oauth | openid | saml | passport
    | << 'auth' | 'auth' >> | password | passkey | webauthn | 'ssl' >> | << 'tls' >> | digest | hmac | << sha \d | sanitiz | helmet | csrf | 'xml' | << 'ws' >> /;
