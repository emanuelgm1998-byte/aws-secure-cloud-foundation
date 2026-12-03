"""Exercise the plan parser with fixture JSON and no Terraform or AWS access."""
from pathlib import Path
import json
import subprocess
import sys
import unittest

SCRIPT = Path(__file__).resolve().parents[2] / "scripts" / "check_plan.py"


class PlanGuardTests(unittest.TestCase):
    def evaluate(self, actions, mode="deploy", profile="starter", complete=True):
        plan = {
            "complete": complete,
            "variables": {"foundation": {"value": {"profile": profile, "account_id": "000000000000"}}},
            "resource_changes": [{"address": "aws_vpc.this", "change": {"actions": actions}}],
        }
        return subprocess.run(
            [sys.executable, str(SCRIPT), "starter", "000000000000", mode],
            input=json.dumps(plan), text=True, capture_output=True, check=False,
        ).returncode

    def test_creation_passes(self):
        self.assertEqual(self.evaluate(["create"]), 0)

    def test_replacement_is_blocked(self):
        self.assertNotEqual(self.evaluate(["create", "delete"]), 0)

    def test_explicit_destroy_can_delete(self):
        self.assertEqual(self.evaluate(["delete"], mode="destroy"), 0)

    def test_wrong_profile_is_blocked(self):
        self.assertNotEqual(self.evaluate(["create"], profile="professional"), 0)

    def test_incomplete_plan_is_blocked(self):
        self.assertNotEqual(self.evaluate(["create"], complete=False), 0)
