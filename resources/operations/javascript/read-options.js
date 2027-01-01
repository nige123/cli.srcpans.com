// Copyright Nige Ltd. Author: Nigel Hamilton.
function run(words, flags, valued) {
    const left = [...words];
    const options = [];
    const rest = [];
    while (left.length) {
        const word = left.shift();
        if (word === "--") return { options, words: [...rest, ...left] };
        if (word === "-" || !word.startsWith("-")) {
            rest.push(word);
            continue;
        }
        const asked = word.startsWith("--") ? longOption(word.slice(2)) : shortOption(word.slice(1));
        options.push(answerTo(asked, left, flags, valued));
    }
    return { options, words: rest };
}

// --name or --name=value.  One letter after two dashes is a slip, not a name.
function longOption(text) {
    const equals = text.indexOf("=");
    const name = equals < 0 ? text : text.slice(0, equals);
    const value = equals < 0 ? undefined : text.slice(equals + 1);
    return { name, value, known: [...name].length > 1 };
}

// -n, -nVALUE, or several flags in one word.
function shortOption(text) {
    const [name] = text;
    return { name, joined: text.slice(name.length), known: true };
}

function answerTo({ name, value, joined, known }, left, flags, valued) {
    if (known && valued.includes(name)) {
        const given = value ?? (joined || left.shift());
        if (given === undefined) throw new Error(`MISSING_VALUE: ${name} needs a value`);
        return [name, given];
    }
    if (!known || !flags.includes(name)) throw new Error(`UNKNOWN_OPTION: there is no option ${name}`);
    if (value !== undefined) throw new Error(`UNEXPECTED_VALUE: ${name} takes no value`);
    if (joined) left.unshift(`-${joined}`);
    return [name, true];
}
