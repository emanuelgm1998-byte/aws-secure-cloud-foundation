"""Exercise the plan parser with fixture JSON and no Terraform or AWS access."""
import json
import subprocess
import sys
import unittest
from pathlib import Path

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


    def test_destroy_cannot_create_update_or_replace(self):
        for actions in (["create"], ["update"], ["delete", "create"], ["create", "delete"]):
            with self.subTest(actions=actions):
                self.assertNotEqual(self.evaluate(actions, mode="destroy"), 0)

    def test_unsupported_or_malformed_actions_are_blocked(self):
        for actions in ([], None, "read", ["unknown"], ["update", "read"], ["forget"], [1]):
            with self.subTest(actions=actions):
                self.assertNotEqual(self.evaluate(actions), 0)

    def test_passive_actions_work_in_both_modes(self):
        for mode in ("deploy", "destroy"):
            for action in ("read", "no-op"):
                with self.subTest(mode=mode, action=action):
                    self.assertEqual(self.evaluate([action], mode=mode), 0)
