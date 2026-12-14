"""Check profile, account and deletion policy without persisting plan JSON."""
import json
import sys

profile, account, mode, *region = sys.argv[1:]
plan = json.load(sys.stdin)
settings = plan.get("variables", {}).get("foundation", {}).get("value", {})
if settings.get("profile") != profile or settings.get("account_id") != account:
    sys.exit("Plan profile or account does not match the authorized target.")
if region and settings.get("region") != region[0]:
    sys.exit("Plan Region does not match the authorized target.")
if plan.get("errored") or plan.get("complete") is False:
    sys.exit("Terraform returned an incomplete plan.")
allowed = {
    "deploy": {"no-op", "read", "create", "update"},
    "destroy": {"no-op", "read", "delete"},
}
if mode not in allowed:
    sys.exit("Unknown change mode.")
changes = plan.get("resource_changes", [])
if not isinstance(changes, list):
    sys.exit("Invalid resource change list.")
counts = {}
for entry in changes:
    change = entry.get("change") if isinstance(entry, dict) else None
    actions = change.get("actions") if isinstance(change, dict) else None
    if not isinstance(actions, list) or not actions or not all(isinstance(a, str) for a in actions):
        sys.exit("Invalid resource actions.")
    if "delete" in actions and mode == "deploy":
        sys.exit("Deletion or replacement requires the documented break-glass process: "
                 + str(entry.get("address", "unknown resource")))
    if len(actions) != 1 or actions[0] not in allowed[mode]:
        sys.exit(f"Unsupported action for {mode}. Review the plan before continuing.")
    action = actions[0]
    counts[action] = counts.get(action, 0) + 1
print("Plan target and change policy verified.")
print(json.dumps({"mode": mode, "actions": counts}, sort_keys=True))
