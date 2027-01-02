// Copyright Nige Ltd. Author: Nigel Hamilton.
// INVARIANT %PROMISE%
// Asks %ROUTINE% every question the recipe is checked with.
//
//     node --test
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { %ROUTINE% } from "../index.js";

const { cases } = JSON.parse(readFileSync(new URL("cases.json", import.meta.url), "utf8"));
for (const { id, inputs, expected } of cases) {
    test(id, () => {
        const answer = JSON.parse(JSON.stringify(%ROUTINE%(...inputs) ?? null));
        assert.deepEqual(answer, expected);
    });
}
