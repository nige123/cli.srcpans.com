// Copyright Nige Ltd. Author: Nigel Hamilton.
function run(message) {
    const text = message.replaceAll("\r\n", "\n");
    const gap = text.indexOf("\n\n");
    const head = gap < 0 ? text : text.slice(0, gap);
    const lines = head.replace(/\n$/, "").replace(/\n[ \t]+/g, " ").split("\n");
    return { headers: lines.map(headerIn), body: gap < 0 ? "" : text.slice(gap + 2) };
}

function headerIn(line) {
    const colon = line.indexOf(":");
    const name = line.slice(0, Math.max(colon, 0));
    if (!/^[!-9;-~]+$/.test(name) || line.includes("\r")) {
        throw new Error("INVALID_MESSAGE: the message does not begin with well formed headers");
    }
    return [name, line.slice(colon + 1).replace(/^[ \t]+/, "").replace(/[ \t]+$/, "")];
}
