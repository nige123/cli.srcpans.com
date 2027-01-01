// Copyright Nige Ltd. Author: Nigel Hamilton.
function run(first, second) {
    return compare(partsOf(first), partsOf(second));
}

// A release comes after everything that led up to it, and words after numbers.
function partsOf(version) {
    const [release, ...led] = version.split("-");
    const before = led.join("-");
    const ledUp = before.split(".").filter((part) => part !== "");
    return [
        release.split(".").map(numberIn),
        before === "" ? 1 : 0,
        ledUp.map((part) => (/^[0-9]+$/.test(part) ? [0, BigInt(part), ""] : [1, 0n, part])),
    ];
}

function numberIn(part) {
    if (!/^[0-9]+$/.test(part)) throw new Error("INVALID_VERSION: a release is numbers with dots between them");
    return BigInt(part);
}

// Lists are compared piece by piece, and a list that ends first comes first.
function compare(one, two) {
    if (!Array.isArray(one)) return Number(one > two) - Number(one < two);
    const shared = Math.min(one.length, two.length);
    for (let at = 0; at < shared; at++) {
        const order = compare(one[at], two[at]);
        if (order) return order;
    }
    return compare(one.length, two.length);
}
