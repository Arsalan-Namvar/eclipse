#!/usr/bin/env python3
"""Exercise the setup state machine without installing, rebooting or editing the desktop."""
import os
from pathlib import Path
import pty
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[1]
# Load the actual functions; do not invoke setup's main on the test user's host.
HARNESS = r'''
source <(sed '$d' "$REPO/setup" | sed '/^REPO=\$(cd /d')
COLOUR=0
in_session() { [[ ${LIVE:-1} == 1 ]]; }
optional_off() { return 1; }
adopt_integration() { return 1; }
pacman() { [[ -f $HOME/installed-$2 ]]; }
aur_helper() { HELPER=helper; }
helper() {
    echo "attempt:$3" >> "$HOME/trace"
    if [[ ${RETRY:-0} == 1 && $(wc -l < "$HOME/trace") == 2 ]]; then touch "$HOME/installed-$3"; else return 1; fi
}
verb_defaults() { stamp app-defaults-v2; }
verb_plugins() { stamp plugins; }
verb_strata() { echo strata >> "$HOME/trace"; [[ ${STRATA_FAIL:-0} == 0 ]] && stamp strata; }
verb_sine() { echo sine >> "$HOME/trace"; stamp sine; }
case $SCENARIO in
    package) install_aur spotify ;;
    pending) if pending_login; then echo pending; else echo complete; fi ;;
    login) verb_first_login ;;
    repair) verb_repair ;;
esac
'''


class InstallFlow(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.home = Path(directory.name)
        self.applied = self.home / '.local/state/impasto/applied'
        self.applied.mkdir(parents=True)
        self.onboard = self.applied.parent / 'onboarding'
        self.onboard.mkdir()
        self.trace = self.home / 'trace'

    def run_flow(self, scenario, replies=None, **options):
        env = dict(os.environ, HOME=str(self.home), XDG_STATE_HOME='', REPO=str(REPO),
                   SCENARIO=scenario, NO_COLOR='1', **options)
        if replies is None:
            completion = subprocess.run(['bash', '-c', HARNESS], env=env, stdin=subprocess.DEVNULL,
                                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=5)
            return completion.returncode, completion.stdout
        master, slave = pty.openpty()
        try:
            with subprocess.Popen(['bash', '-c', HARNESS], env=env, stdin=slave,
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) as process:
                os.write(master, replies.encode())
                try:
                    output, _ = process.communicate(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.communicate()
                    raise
                return process.returncode, output
        finally:
            os.close(slave)
            os.close(master)

    def test_skip_retries_only_the_failed_app_and_reports_repair(self):
        status, output = self.run_flow('package', 'invalid\nr\ns\n')
        self.assertEqual(status, 0, output)
        self.assertIn('Run eclipse repair', output)
        self.assertEqual(self.trace.read_text().splitlines(), ['attempt:spotify'] * 2)
        self.assertTrue((self.onboard / 'skip-package-spotify').exists())

    def test_retry_success_does_not_save_a_skip(self):
        (self.onboard / 'skip-package-spotify').touch()
        status, output = self.run_flow('package', 'r\n', RETRY='1')
        self.assertEqual(status, 0, output)
        self.assertFalse((self.onboard / 'skip-package-spotify').exists())

    def test_cancel_and_unattended_fail_without_saving_a_skip(self):
        for replies in ('c\n', None):
            with self.subTest(replies=replies):
                status, output = self.run_flow('package', replies)
                self.assertNotEqual(status, 0, output)
                self.assertFalse((self.onboard / 'skip-package-spotify').exists())

    def test_required_failure_does_not_prevent_later_steps(self):
        (self.onboard / 'ready').touch()
        (self.onboard / 'optional-reviewed').touch()
        (self.applied / 'app-defaults-v2').touch()
        (self.applied / 'plugins').touch()
        # Strata fails once, the user continues, and Sine is completed.
        status, output = self.run_flow('login', 'c\n', STRATA_FAIL='1')
        self.assertEqual(status, 0, output)
        self.assertIn('still pending', output)
        self.assertTrue((self.applied / 'sine').exists())
        self.assertEqual(self.trace.read_text().splitlines(), ['strata', 'sine'])
        (self.onboard / 'skip-package-strata-bin').touch()
        self.assertEqual(self.run_flow('pending'), (0, 'complete\n'))

    def test_repair_queues_session_work_without_triggering_other_setup(self):
        (self.onboard / 'skip-package-strata-bin').touch()
        (self.home / 'installed-strata-bin').touch()
        status, output = self.run_flow('repair', '1\ny\n', LIVE='0')
        self.assertEqual(status, 0, output)
        self.assertIn('first-login setup will finish this', output)
        self.assertFalse((self.onboard / 'skip-package-strata-bin').exists())
        self.assertTrue((self.onboard / 'queued-strata').exists())
        self.assertFalse((self.onboard / 'ready').exists())
        self.assertEqual(self.run_flow('pending'), (0, 'pending\n'))


if __name__ == '__main__':
    unittest.main()
