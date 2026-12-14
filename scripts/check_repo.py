"""Verify Markdown targets, SVG syntax and architecture/profile documentation coverage."""
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

root = Path(__file__).resolve().parents[1]
errors = []
for markdown in root.rglob("*.md"):
    content = markdown.read_text(encoding="utf-8")
    for link in re.findall(r"\]\(([^\s)]+)\)", content):
        if link.startswith(("https://", "http://", "#", "mailto:")):
            continue
        target = (markdown.parent / link.split("#")[0]).resolve()
        if not target.exists() or not target.is_relative_to(root):
            errors.append(f"{markdown.relative_to(root)}: invalid local reference {link}")
for svg in root.rglob("*.svg"):
    ET.parse(svg)
profiles = {
    "starter": set(),
    "professional": {"s3_endpoint", "trail", "flow", "kms", "monitoring"},
    "enterprise": {"s3_endpoint", "trail", "flow", "kms", "monitoring", "guardduty", "config", "security_hub"},
}
for profile, expected_flags in profiles.items():
    sample = root / f"terraform/environments/{profile}/foundation.tfvars.example"
    backend = root / f"terraform/environments/{profile}/backend.hcl.example"
    settings = sample.read_text(encoding="utf-8")
    if not re.search(rf'profile\s*=\s*"{profile}"', settings):
        errors.append(f"{profile}: profile sample does not match directory")
    flags = set(re.findall(r"^\s*(\w+)\s*=\s*true\s*$", settings, re.MULTILINE))
    if flags != expected_flags or not re.search(r'^\s*nat\s*=\s*"none"', settings, re.MULTILINE):
        errors.append(f"{profile}: sample flags or NAT setting differ from the published profile")
    if f"foundation/{profile}/terraform.tfstate" not in backend.read_text(encoding="utf-8"):
        errors.append(f"{profile}: backend sample does not match state key convention")
diagram_labels = {
    "high-level": ("Amazon VPC", "State bucket", "Audit and telemetry", "Security posture"),
    "network": ("Public subnet · AZ 1", "Public subnet · AZ 2", "Application · AZ 1", "Application · AZ 2", "Data · AZ 1", "Data · AZ 2", "S3 gateway endpoint"),
    "security": ("CloudTrail", "AWS Config", "GuardDuty", "Security Hub CSPM", "AWS Budgets"),
    "deployment": ("Plan role", "Saved plan", "Protected approval", "Deployment role", "Apply saved plan"),
    "components": ("Identity module", "Networking", "Encryption", "Logging", "Security", "Monitoring", "Budgets"),
}
for name, labels in diagram_labels.items():
    path = root / f"architecture/diagrams/{name}.svg"
    if not path.is_file():
        errors.append(f"Missing diagram {name}")
        continue
    diagram = path.read_text(encoding="utf-8")
    if "ICON:" in diagram or any(label not in diagram for label in labels):
        errors.append(f"{name}: diagram labels or embedded icons are incomplete")
if errors:
    sys.exit("\n".join(errors))
print("Markdown targets, SVG syntax and profile sample conventions passed.")
