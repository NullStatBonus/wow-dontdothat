import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import revision3  # noqa: E402
import revision4  # noqa: E402
from test_revision3 import RULES, entry  # noqa: E402


def build(statements, v2=None, v3=None):
    statements = [dict({"class": "T", "source": "method", "spec": "B"}, **s) for s in statements]
    return revision4.build_revision4(RULES, {}, {"T": v2 or {}}, {"T": v3 or {}}, statements)


class Revision4Test(unittest.TestCase):
    def test_it_starts_from_revision_3_not_revision_2(self):
        v2 = {2: {2: [entry("noGain", source="computed")], 3: [entry("noGain", source="computed")]}}
        v3 = {2: {2: []}}  # revision 3 buys rank 2 again
        entries, _ = build([{"spell": "Wave", "op": "skip", "arg": [4]}], v2, v3)
        self.assertEqual(sorted(entries["T"][2]), [4])

    def test_only_changed_ranks_are_listed_and_a_dropped_skip_is_an_empty_list(self):
        v3 = {2: {3: [entry("noGain", source="computed")]}}
        entries, report = build([{"spell": "Wave", "op": "all"}], v3=v3)
        self.assertEqual(entries["T"][2][3], [entry("noGain", ["A"], source="computed")])
        self.assertEqual(report["stats"]["dropped"], 1)
        entries, _ = build([{"spec": spec, "spell": "Wave", "op": "all"} for spec in ("A", "B")], v3=v3)
        self.assertEqual(entries["T"][2], {3: []})

    def test_a_later_statement_replaces_an_earlier_one_and_carries_its_tier(self):
        entries, _ = build([{"spell": "Aura", "op": "all"}, {"spell": "Aura", "op": "after", "arg": 10, "tier": "deferLow"}])
        self.assertEqual(sorted(entries["T"][3]), [2, 3])
        self.assertEqual(entries["T"][3][2], [dict(entry("guideUselessAfter", ["B"], source="guideMethod", n=10), tier="deferLow")])

    def test_the_shipped_statements_name_real_guide_pages(self):
        statements = revision3.load_statements("revision4.json")
        self.assertTrue(statements)
        for s in statements:
            self.assertTrue(s["page"].startswith("https://www."), s)
            self.assertRegex(s["updated"], r"^2026-\d\d-\d\d$")
            self.assertIn(s["source"], revision3.SOURCES)
            self.assertIn(s.get("tier"), (None, "deferLow"))


if __name__ == "__main__":
    unittest.main()
