#!/usr/bin/env python3
# ╭──────────────────────────────────────────────────────────────────────────╮
# │                                                                          │
# │   V E R S I O N                                                          │
# │   the checkout impasto was installed from · what it has waiting          │
# │                                                                          │
# │   github.com/andreumassanet/impasto                                      │
# │                                                                          │
# ╰──────────────────────────────────────────────────────────────────────────╯

"""Check Eclipse's official package revision or a source checkout's remote.

The checkout is told, never looked for: `setup sync` records its path, the
version it copied and the tree of what it copied, and the shell passes them
in. `check` fetches first and `status` answers from what was fetched before.
The fetch never asks for anything — no terminal prompt, no ssh password — so a
remote needing credentials is offline rather than a wait.

For a package, `package-check` compares revisions with a read-only query of
Eclipse's official main branch. Nothing is pulled or installed here.
"""

import json
import os
from pathlib import Path
import re
import subprocess
import sys

# Commits carried to the panel. The count is `behind`, whole.
LISTED = 12

FETCH_TIMEOUT = 25
OFFICIAL_REPO = "https://github.com/Arsalan-Namvar/eclipse.git"
PACKAGE_REVISION = Path("/usr/share/eclipse/revision")

ENV = dict(os.environ, LANG="C", LC_ALL="C",
           GIT_TERMINAL_PROMPT="0",
           GIT_SSH_COMMAND="ssh -oBatchMode=yes",
           GIT_OPTIONAL_LOCKS="0")


def git(repo, *args, timeout=15):
    try:
        return subprocess.run(["git", "-C", repo, *args], capture_output=True,
                              text=True, timeout=timeout, env=ENV)
    except (OSError, subprocess.TimeoutExpired) as error:
        print(f"git {args[0]} failed: {error}", file=sys.stderr)
        return None


def out(result):
    return result.stdout.strip() if result is not None and result.returncode == 0 else ""


def installed_commit(repo, version):
    """The commit `setup sync` recorded, or "" when this checkout lacks it."""
    name = version.removesuffix("-dirty")
    if not name or name == "unknown":
        return ""
    return out(git(repo, "rev-parse", "--verify", "--quiet", f"{name}^{{commit}}"))


def synced_commit(repo, base, upstream, tree):
    """The newest commit on the way whose tree is the one a sync copied.

    Edits synced before they were committed are on the desk already; the
    commit that records them, and every one before it, is not waiting.
    """
    if not tree:
        return ""
    for line in out(git(repo, "log", "--format=%H %T",
                        f"{base}..{upstream}")).splitlines():
        commit, _, commit_tree = line.partition(" ")
        if commit_tree == tree:
            return commit
    return ""


def official_revision():
    # Ignore both the caller's checkout and user/system Git configuration:
    # a locally configured URL rewrite must not determine an official update.
    env = {"PATH": "/usr/bin:/bin", "GIT_CONFIG_GLOBAL": os.devnull,
           "GIT_CONFIG_NOSYSTEM": "1", "GIT_TERMINAL_PROMPT": "0"}
    try:
        result = subprocess.run(
            ["git", "ls-remote", "--exit-code", OFFICIAL_REPO, "refs/heads/main"],
            capture_output=True, text=True, timeout=FETCH_TIMEOUT, cwd="/", env=env)
    except (OSError, subprocess.TimeoutExpired) as error:
        print(f"Official Eclipse revision check failed: {error}", file=sys.stderr)
        return ""
    revision = re.fullmatch(r"([0-9a-f]{40})\trefs/heads/main", out(result))
    if not revision:
        if result.stderr:
            print(result.stderr.strip(), file=sys.stderr)
        return ""
    return revision[1]


def package_report():
    try:
        installed = PACKAGE_REVISION.read_text().strip()
    except OSError:
        return {"available": False}
    if not re.fullmatch(r"[0-9a-f]{40}", installed):
        return {"available": False}
    revision = official_revision()
    return {"available": True, "offline": not revision,
            "target": revision[:12] if revision != installed else ""}


def report(repo, fetch, version="", tree=""):
    if not repo or out(git(repo, "rev-parse", "--is-inside-work-tree")) != "true":
        return {"available": False}

    branch = out(git(repo, "rev-parse", "--abbrev-ref", "HEAD"))
    # Without an upstream there is nothing to compare against, and `setup
    # update` has nothing to pull: it installs what is already here.
    upstream = out(git(repo, "rev-parse", "--abbrev-ref",
                       "--symbolic-full-name", "@{upstream}"))
    answer = {"available": True, "branch": branch, "upstream": upstream,
              "behind": 0, "ahead": 0, "target": "", "commits": [],
              "offline": False}
    if not upstream:
        return answer

    if fetch:
        result = git(repo, "fetch", "--quiet", "--tags",
                     upstream.split("/", 1)[0], timeout=FETCH_TIMEOUT)
        if result is None or result.returncode != 0:
            if result is not None:
                print(result.stderr.strip(), file=sys.stderr)
            # The counts below still answer, from the last fetch.
            answer["offline"] = True

    # What each side has that the other does not. Commits of your own are
    # what stops `pull --ff-only`, so they are reported rather than counted
    # into the total.
    counts = out(git(repo, "rev-list", "--left-right", "--count",
                     f"HEAD...{upstream}")).split()
    if len(counts) == 2 and all(count.isdigit() for count in counts):
        answer["ahead"] = int(counts[0])
        answer["behind"] = int(counts[1])

    # Waiting is counted from what was installed: a pull that landed and an
    # install that stopped leave HEAD current and the desk behind it.
    base = installed_commit(repo, version) or "HEAD"
    base = synced_commit(repo, base, upstream, tree) or base
    if base != "HEAD":
        waiting = out(git(repo, "rev-list", "--count", f"{base}..{upstream}"))
        if waiting.isdigit():
            answer["behind"] = int(waiting)
    if answer["behind"] == 0:
        return answer

    answer["commits"] = [
        {"hash": line.split("\t", 1)[0], "subject": line.split("\t", 1)[1]}
        for line in out(git(repo, "log", f"--max-count={LISTED}",
                            "--pretty=%h\t%s", f"{base}..{upstream}")).splitlines()
        if "\t" in line]
    # What the version figure would read after the update: the remote's own
    # describe, in the shape `setup` records this one in.
    answer["target"] = out(git(repo, "describe", "--tags", "--always",
                               "--abbrev=7", upstream))
    return answer


def main():
    verb = sys.argv[1] if len(sys.argv) > 1 else "status"
    if verb == "package-revision":
        revision = official_revision()
        if not revision:
            sys.exit(1)
        print(revision)
        return
    if verb == "package-check":
        print(json.dumps(package_report()))
        return
    repo = sys.argv[2] if len(sys.argv) > 2 else ""
    version = sys.argv[3] if len(sys.argv) > 3 else ""
    tree = sys.argv[4] if len(sys.argv) > 4 else ""
    if verb not in ("status", "check"):
        print(f"Unknown verb: {verb}", file=sys.stderr)
        print(json.dumps({"available": False}))
        return
    print(json.dumps(report(repo, verb == "check", version, tree)))


if __name__ == "__main__":
    main()
