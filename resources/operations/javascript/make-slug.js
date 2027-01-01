// Copyright Nige Ltd. Author: Nigel Hamilton.
function run(title) {
    const plain = title.normalize("NFD").replace(/\p{Mn}/gu, "").toLowerCase();
    return (plain.match(/[a-z0-9]+/g) ?? []).join("-");
}
