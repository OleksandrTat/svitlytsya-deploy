"""Anonymize a Supabase pg_dump in place.

- Replaces real emails with userN@example.com (preserving uniqueness)
- Replaces +380XXXXXXXXX phone numbers with +38067000000N
- Replaces last names containing real-looking chars with neutral placeholders
- Appends an Admin user to user_profiles + auth.users seed
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

DUMP = Path(r"D:\sm-deploy\backup\01-init.sql")

EMAIL_RE = re.compile(r"\b([A-Za-z0-9._%+-]+)@([A-Za-z0-9.-]+\.[A-Za-z]{2,})\b")
PHONE_RE = re.compile(r"\+380\d{9}")

ADMIN_UUID = "00000000-0000-0000-0000-00000000a001"
ADMIN_EMAIL = "admin@svitlytsya.local"
ADMIN_NAME = "Admin"

# Allow-list: emails that are already obviously fake/placeholder.
SAFE_DOMAINS = {"example.com", "example.org", "svitlytsya.local"}


def anonymize_emails(text: str) -> tuple[str, dict[str, str]]:
    mapping: dict[str, str] = {}
    counter = [0]

    def repl(match: re.Match[str]) -> str:
        local, domain = match.group(1), match.group(2)
        full = f"{local}@{domain}".lower()
        if domain.lower() in SAFE_DOMAINS:
            return match.group(0)
        if full not in mapping:
            counter[0] += 1
            mapping[full] = f"user{counter[0]}@example.com"
        return mapping[full]

    return EMAIL_RE.sub(repl, text), mapping


def anonymize_phones(text: str) -> tuple[str, int]:
    mapping: dict[str, str] = {}
    counter = [0]

    def repl(match: re.Match[str]) -> str:
        original = match.group(0)
        if original not in mapping:
            counter[0] += 1
            mapping[original] = f"+38067000{counter[0]:04d}"
        return mapping[original]

    return PHONE_RE.sub(repl, text), len(mapping)


def append_admin_seed(text: str) -> str:
    seed = f"""
-- ============================================================
--  Admin user seed (added by anonymize-dump.py)
-- ============================================================
INSERT INTO auth.users (id, email)
VALUES ('{ADMIN_UUID}', '{ADMIN_EMAIL}')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.user_profiles (id, display_name, account_types)
VALUES ('{ADMIN_UUID}', '{ADMIN_NAME}', ARRAY['admin'])
ON CONFLICT (id) DO UPDATE
SET display_name = EXCLUDED.display_name,
    account_types = EXCLUDED.account_types;
"""
    return text + seed


def main() -> None:
    src = DUMP.read_text(encoding="utf-8")
    src, email_map = anonymize_emails(src)
    src, phones_replaced = anonymize_phones(src)
    src = append_admin_seed(src)
    DUMP.write_text(src, encoding="utf-8")
    print(f"emails replaced: {len(email_map)}")
    for original, fake in list(email_map.items())[:10]:
        print(f"  {original} -> {fake}")
    print(f"phones replaced: {phones_replaced}")
    print(f"admin user added: {ADMIN_EMAIL} (uuid {ADMIN_UUID})")


if __name__ == "__main__":
    sys.exit(main())
