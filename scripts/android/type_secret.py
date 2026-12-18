"""Types a test-account field into the focused field without printing it (JOKKO, 18/12/2026).
The secret JOKKO_TEST_LOGINS is JSON keyed by app id: {"<app id>": {"email": "...", "password": "..."}}.
Usage: python3 scripts/android/type_secret.py email|password
Only test accounts of the test server belong there: a tester agent works for the app it opens."""
import json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from type import type_text  # noqa: E402


def field_value(raw, app_id, field):
    try:
        logins = json.loads(raw or "{}")
    except ValueError:
        return None
    value = (logins.get(app_id) or {}).get(field) if isinstance(logins, dict) else None
    return value if isinstance(value, str) and value else None


if __name__ == "__main__":
    field = sys.argv[1] if len(sys.argv) > 1 else ""
    if field not in ("email", "password"):
        sys.exit("usage: type_secret.py email|password")
    value = field_value(os.environ.get("JOKKO_TEST_LOGINS"), os.environ.get("APP_ID", ""), field)
    if value is None:
        sys.exit("no test account for this app: report it as a finding and continue without signing in")
    env = {k: v for k, v in os.environ.items() if k not in ("ECR_ACTION_LOG", "JOKKO_TEST_LOGINS")}
    type_text(value, env=env)  # the action log never receives the value
    print("typed the test account " + field + ": check it on the next screenshot")
