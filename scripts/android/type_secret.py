"""Types a test-account field into the focused field without printing it (JOKKO, 18/12/2026).
run_agent.sh keeps the entry of this app from the secret JOKKO_TEST_LOGINS (JSON keyed by app id) in a 0600
file in a fresh 0700 folder with a random name ($RUNNER_TEMP/jokko-login.XXXXXXXX/login.json, a path never given
to the agent) and removes the secret from the agent's environment.
Usage: python3 scripts/android/type_secret.py email|password
Only test accounts of the test server belong there: a tester agent works for the app it opens."""
import glob, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from type import type_text  # noqa: E402


def field_value(raw, field):
    try:
        login = json.loads(raw or "{}")
    except ValueError:
        return None
    value = login.get(field) if isinstance(login, dict) else None
    return value if isinstance(value, str) and value else None


def read_login_file(path):
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except (OSError, TypeError):
        return None


if __name__ == "__main__":
    field = sys.argv[1] if len(sys.argv) > 1 else ""
    if field not in ("email", "password"):
        sys.exit("usage: type_secret.py email|password")
    found = sorted(glob.glob(os.path.join(os.environ.get("RUNNER_TEMP") or "/tmp", "jokko-login.*", "login.json")))
    value = field_value(read_login_file(found[-1]) if len(found) == 1 else None, field)
    if value is None:
        sys.exit("no test account for this app: report it as a finding and continue without signing in")
    # type_text reads the action log path from os.environ itself: remove it here, so the value is never noted.
    os.environ.pop("ECR_ACTION_LOG", None)
    type_text(value)
    print("typed the test account " + field + ": check it on the next screenshot")
