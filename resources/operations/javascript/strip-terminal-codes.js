// Copyright Nige Ltd. Author: Nigel Hamilton.
function run(text) {
    const strings = /\x1b[\]PX^_][^\x07\x1b]*(?:\x07|\x1b\\)/;
    const controls = /(?:\x1b\[|\x9b)[0-?]*[ -/]*(?:[@-~]|$)/;
    const others = /\x1b[ -/]*[0-~]/;
    return text.replace(new RegExp([strings, controls, others].map((code) => code.source).join("|"), "g"), "");
}
