// Copyright Nige Ltd. Author: Nigel Hamilton.
function run(bytes) {
    if (!/^[0-9a-fA-F]{32}$/.test(bytes)) throw new Error("INVALID_BYTES: give 16 bytes, as 32 hex digits");
    const kept = bytes.toLowerCase().match(/../g).map((pair) => parseInt(pair, 16));
    kept[6] = (kept[6] & 0x0f) | 0x40; // version 4
    kept[8] = (kept[8] & 0x3f) | 0x80; // the variant in the standard
    const hex = kept.map((byte) => byte.toString(16).padStart(2, "0")).join("");
    return hex.replace(/^(.{8})(.{4})(.{4})(.{4})/, "$1-$2-$3-$4-");
}
