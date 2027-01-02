// Copyright Nige Ltd. Author: Nigel Hamilton.
function run(title) {
    // NFD splits é into e and its accent, so the accent can go and the e stay.
    const plain = title.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase();
    return (plain.match(/[a-z0-9]+/g) ?? []).join("-");
}
