"""Revision 4 of the rank-skip list: revision 3 plus the guide statements in revision4.json.

Revision 4 inherits revision 3 and lists only the ranks whose entry changed for at least one spec. It combines its
statements the way revision 3 does (revision3.py). A statement may carry a "tier" of "deferLow", for advice that says
a rank is not worth it yet rather than that it is not worth its price.
"""
import revision3


def build_revision4(rules, v1, v2, v3, statements=None):
    """Returns (entries, report) like revision3.build_revision3. statements defaults to revision4.json."""
    if statements is None:
        statements = revision3.load_statements("revision4.json")
    return revision3.combine(rules, revision3.state_of(rules, v1, v2, v3), statements)
