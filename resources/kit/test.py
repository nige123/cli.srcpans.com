# Copyright Nige Ltd. Author: Nigel Hamilton.
# INVARIANT %PROMISE%
# Asks %ROUTINE% every question the recipe is checked with.
#
#     python3 -B t/test_cases.py
import json
import pathlib
import sys
import unittest

here = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(here.parent))

from %PACKAGE% import %ROUTINE%  # noqa: E402


class Cases(unittest.TestCase):
    def test_every_case(self):
        for case in json.loads((here / "cases.json").read_text("utf-8"))["cases"]:
            with self.subTest(case["id"]):
                answer = json.loads(json.dumps(%ROUTINE%(*case["inputs"])))
                self.assertEqual(answer, case["expected"])


if __name__ == "__main__":
    unittest.main()
