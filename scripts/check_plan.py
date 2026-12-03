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
if mode == "deploy":
    deletes = [
        change["address"]
        for change in plan.get("resource_changes", [])
        if "delete" in change["change"]["actions"]
    ]
    if deletes:
        sys.exit("Deletion or replacement requires the documented break-glass process: " + ", ".join(deletes))
elif mode != "destroy":
    sys.exit("Unknown change mode.")
print("Plan target and change policy verified.")
