// Copyright Nige Ltd. Author: Nigel Hamilton.
// One question in, one answer out: an operation that travels with srcpans
// and is handed over as text.

// Each operation is a file that defines run().  One may ask for another.
function shipped(sources) {
    const ready = new Map();
    return function operation(name) {
        if (!ready.has(name)) {
            const load = new Function("operation", `"use strict";\n${sources[name]}\nreturn run;`);
            ready.set(name, load(operation));
        }
        return ready.get(name);
    };
}

// An operation refuses by throwing with its code first: "NOT_FOUND: why".
function answerOf(run, inputs) {
    try {
        return { result: run(...inputs) ?? null };
    }
    catch (problem) {
        const words = String(problem?.message ?? problem);
        const code = /^([A-Z][A-Z0-9_]+): (.*)/s.exec(words);
        return code ? { error: code[1], message: code[2] } : { error: "ADAPTER_FAILED", message: words };
    }
}

async function everythingAsked() {
    const pieces = [];
    for await (const piece of process.stdin) pieces.push(piece);
    return JSON.parse(Buffer.concat(pieces).toString("utf8"));
}

try {
    const question = await everythingAsked();
    const run = shipped(question.sources)(question.operation);
    process.stdout.write(JSON.stringify({ answers: question.many.map((inputs) => answerOf(run, inputs)) }));
}
catch (problem) {
    process.stderr.write(`${problem}\n`);
    process.exitCode = 1;
}
