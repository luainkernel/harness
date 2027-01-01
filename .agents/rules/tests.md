---
paths:
  - "**/tests/**"
---

# Tests

Tests are shell scripts emitting KTAP plus a kernel side Lua script.

* the description of what a test does goes in the `.sh`. The `.lua` gets one line pointing back at it;
* skip, do not fail, when the kernel lacks a required config, read from the kernel's configuration and
  not from the binding answering nil: a binding that did not build answers nil too, and its skip then
  reads as the kernel's;
* mark `dmesg` before the run, read only what came after, and `check_dmesg` at the end;
* clean up in a `trap`, and run the cleanup once up front as well;
* the cleanup undoes everything any case can create, not only what the happy path stops inline: a case
  that fails before its own teardown leaves its runtime registered, and the next run finds it already
  there. A new case extends the cleanup in the commit that adds it;
* a test that guards a kernel crash is not proved by removing the guard: that reproduces the crash,
  and on the shared host it is a forced reboot, which the maintainer authorizes beforehand
  (`crash-guard.sh`). Its discrimination rests on the message it asserts, read from the kernel that prints
  it, which the pattern of `check_dmesg` must match. A line is such a guard by what the kernel reads without
  it, whatever its name: a release, an unregister or the order of two calls is one where, without it, a
  finalizer, a callback or the unload reaches a pointer that is not set or is freed. So before a defect is
  planted, what it leaves behind is traced in the source to each reader, past the verdict of the case and
  up to the end of the runtime and the unload;
* a case tears down before it reads its verdict: every program it attached, pin it made and script it
  started is undone before the first check, so a failing check leaves nothing for the next case to
  trip on;
* a test that mounts or unmounts, or runs a tool that does, runs in a mount namespace of its own,
  `unshare --mount`: in the host's, a wrong path unmounts the host's filesystems;
* a test does not depend on what else runs on the host: when a host process — a network manager, say
  — can race it by acting on a resource the test created, make the test robust to any such process,
  not wired to silence one by name, which does not carry to another distro or to CI;
* a case the host skips for the version of a tool or a library runs there once that version is installed,
  before the change is brought, and keeps its skip for a host without it;
* a case pins a refusal the API makes, never a capability it gave up: the lost capability becomes the
  contract, and restoring it has to delete a green test;
* coverage means the matrix of operation by type by outcome, including the successes, not a list of
  features and not only the error paths;
* prove the test discriminates: commit, plant the defect as a patch, watch the case fail, restore with
  `git apply -R` of it and run again, each step a call of its own, and break the property the issue
  requires, not only the mechanism. The defective side has to compile, or the suite runs against the modules
  already installed and its green run reads as a test that does not discriminate. The defect is keyed on
  something only its test produces, or is planted right after a reload and its test run alone. The proof is
  run, not argued: a message the test's header says `check_dmesg` reads is one that build printed, and one
  `KTAP_ERRORS`, the pattern of the project's test library, matches (`test-harness.sh`);
* a test over an enumerated set is proved once for each member, and one of a dispatch once for each branch: an
  entry removed or a branch broken while the suite stays green is one the test does not cover;
* `might_sleep()` prints only on a kernel built with `CONFIG_DEBUG_ATOMIC_SLEEP`: on one without it no case
  can fail on a sleep, and the requirement is said unproved there. It reports once per `HZ` across the kernel, so in the whole
  suite a case that reaches the same path first takes the report, and the suite failing on the defect proves
  the requirement;
* a case whose stimulus the defective build would wait on forever asks first for a value that build
  gets wrong and returns from, so the discrimination proof fails there instead of hanging the cycle;
* a case whose stimulus only exists on a busy machine is forced, not waited for: a race with the
  percpu creation window is covered by pinning the call to the CPU whose runtime is published last,
  not by a syscall an idle host never makes. A test
  that passes because the race is rare is not covering the race;
* a test for an exactly once property runs on the path where that property is structural, and the
  header says which path and why. The same assertion on a path that can migrate CPUs mid way passes
  for the wrong reason;
* a test that wedges the host when the fix is absent, rather than failing, checks before its stimulus
  that the loaded module carries the fix, by a symbol only the fixed build has in `/proc/kallsyms`, or,
  where the check is inline and has no symbol, by its message read from the module file
  (`grep -aF "$REFUSAL" "$(modinfo -n <module>)"`), and skips when it does not: a test run by hand runs
  against whatever is loaded. A comparison of `srcversion` alone proves that the loaded module is the
  installed file and nothing about the file, so a checkout ahead of its install runs the case against the
  old module;
* a failure is read before anything is run again: a rerun that passes measures the rerun and not the
  code, and the ring buffer is no record, since a test clears it at its start. The journal keeps every
  unit's lines (`tools/journal.sh`), and the window around the test's own prints shows a host process
  acting on what the test created; the errno the line carries is matched to the kernel function that
  returns it between the last print that came out and the one that did not.

A test is not done until the README the project keeps of its tests, `tests/README.md` in Lunatik,
describes it and its suite runs it, a new suite included. Same commit, or a fixup of it.

