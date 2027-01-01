// Copyright Nige Ltd. Author: Nigel Hamilton.
const SETTING = /(?:export[ \t]+)?([A-Za-z_][A-Za-z0-9_]*)[ \t]*=/;
const QUOTED = /[ \t]*(?:'([^']*)'|"((?:[^"\\]|\\.)*)")[ \t]*(?:#[^\n]*)?/;
const PLAIN = /(?![ \t]*['"])([^\n]*)/;
const LINE = `[ \\t]*(?:${SETTING.source}(?:${QUOTED.source}|${PLAIN.source})|#[^\\n]*)?(?:\\n|$)`;
const ESCAPES = { n: "\n", r: "\r", t: "\t", '"': '"', "\\": "\\" };

function run(given) {
    const text = given.replace(/^\ufeff/, "").replace(/\r+\n/g, "\n");
    const line = new RegExp(LINE, "sy");
    const settings = new Map();
    while (line.lastIndex < text.length) {
        const at = line.lastIndex;
        const read = line.exec(text);
        if (!read) throw new Error(`INVALID_SETTINGS: line ${text.slice(0, at).split("\n").length} cannot be read`);
        const [, name, single, double, bare] = read;
        if (name) settings.set(name, single ?? unescaped(double) ?? withoutComment(bare));
    }
    return Object.fromEntries(settings);
}

function unescaped(text) {
    return text?.replace(/\\(.)/gs, (all, letter) => ESCAPES[letter] ?? all);
}

function withoutComment(text) {
    return text.replace(/[ \t]#.*/s, "").replace(/^[ \t]+/, "").replace(/[ \t]+$/, "");
}
