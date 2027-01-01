// Copyright Nige Ltd. Author: Nigel Hamilton.
const SAFE = { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" };

function run(text) {
    return text.replace(/[&<>"']/g, (letter) => SAFE[letter]);
}
