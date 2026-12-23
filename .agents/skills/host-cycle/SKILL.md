---
name: host-cycle
description: Build, install and run a project's kernel modules and tests on the host every session shares, and recover from a wedged device, a pinned module, a stale install or a vermagic mismatch. Use when building a tree for the host, running a suite or an example, or debugging a module that will not load or unload.
---

What holds for any project whose cycle loads modules into the host's kernel. The project's own commands,
its CLI, its install target and its suite, are in its own cycle skill, which defers here for the shared
host. Where a script is named below, `tools/checks.md` says what it reads.

# One cycle at a time

* Two operations on the device at once wedge it and leave processes in D state. `ps` answers for the
  instant it ran, so a build, install and run takes the lock: `bash tools/lunatik-host <command>` runs it
  with the lock held, names the holder while it waits, runs `tools/checks/disk.sh` first, and releases on
  exit however the command ends. A command that timed out in the tool did not die: its `sudo` child keeps
  holding the device, so confirm the child is gone before relaunching.
* Where root takes a credential and the session has no terminal, each `sudo` the lock runs is written in
  the form the machine's notes give for root. One `sudo` run before the lock does not serve them: with no
  terminal, sudo keeps the credential for the commands of one parent process (sudoers(5),
  `timestamp_type`), and a `bash -c` under the lock is another, which has each of them refused, so nothing
  is installed or run (luainkernel/lunatik#2701).
* The installed tree is shared too. A suite run whose totals do not match the tests in the session's own
  worktree is a mixed install, one session's modules against another's scripts, and measures neither.
* What a worktree holds built and not run is code nobody ran: a cycle run in a worktree that is not the
  session's own installs its author's untested edit, and an edit left built while its author waits on a
  question is a crash any session can trigger. An edit is built, installed and run in one step, or
  reverted before the session pauses.
* A cycle queued on the lock reads the worktree when it gets the lock, not when it was queued: a rebase or
  a `make` in a worktree with a cycle queued or running measures a mixed tree, and a script a cycle is
  executing is replaced by a new file and a `mv`, never edited in place, since bash goes on reading the
  new file from the old offset. A script a cycle reruns lives under `scratch/`, since the reboot a crash
  forces clears `/tmp`.
* A tree that drops a crash guard is not installed or run on the shared host (`tools/checks.md`,
  `crash-guard.sh`): the test that covers it reproduces the crash, and an experiment needs the
  maintainer's authorization first.

# What was installed is what is tested

* A new worktree, made by `tools/worktree.sh add`, which fills its submodules, runs the build before
  any install, and installs through the project's full target, never a partial one. A build or an install
  whose output was silenced fails unseen, and every run after it tests the mix: an install that stops at
  a missing build output leaves the previous install's modules, scripts and tests in place.
* "Clean" is the exit status of the build, never an empty `grep` for `warning` or `error`: a `make` that
  died on `No rule to make target` matches neither word. `make install` does not build, so after a rebase
  the build comes first.
* Before a result is read, what sits under the install path is confirmed to be the tree under test: its
  timestamp, a grep for a symbol only the branch has, and the `srcversion` of each loaded module against
  the tree's.
* A command that changes a worktree, `git am`, `checkout` or `make`, carries `cd <worktree> &&`: one run
  without it landed on another branch and the suite of one pull request measured another's.
* A suite that unloads the modules when it ends leaves a test script run by hand afterwards to skip with
  `not loaded` until the next reload: that unload is the CLI's, not a leak.
* A formal test is trusted over manual poking: `run`, `stop`, `ip`, `iw`, `rmmod` by hand leave an
  interface in the wrong mode, an orphan module pinning the core, a script still registered. A known
  clean baseline is restored before a run and after, so what the next run sees is the code under test.
* A tool the cycle needs is installed, by merit and at the version the project supports (`design.md`),
  and a case the host cannot run for the version of a tool installed there runs once that version is.

# When something will not load or unload

* A kernel upgrade leaves the installed modules built for the previous kernel, which fail to load with
  `Exec format error`, a vermagic mismatch: reinstall the headers, clean, build and reinstall before the
  next reload. A module that needs the running kernel's BTF at build time, or a tool packaged per kernel,
  fails at load or at the first program that uses it until both are installed.
* A module loaded from another build escapes a reload that unloads only the modules its CLI lists, and
  pins the core: diff `lsmod` against the list the CLI installed, and `rmmod` the orphan, the one case
  where a manual `rmmod` is the fix.
* Autogen output and other untracked build state does not follow a branch switch: the symptom is a nil
  index at run time and not a build error, and the build regenerates it from a clean stamp.
* A kernel thread that outlives its runtime pins its module, and a leaked reference does too, and every
  cycle after it adds to the count: a test that spawns a thread gives its body work that ends. A module
  held by a loaded eBPF program that calls one of its kfuncs is freed by removing what keeps the program
  loaded, its pin, its link or its attachment, which `bpftool prog show` and `bpftool net show` list.
* A host the lock refuses as pinned is described as what holds it and since when, and no reboot is said
  to be needed, or asked for, before a trace shows that nothing else releases the reference: the message
  of the check is its hypothesis and not a trace, and the process that held the module was another
  session's, which knew how to release it.
* A wedged device, a process that stays in D on the next look (one look is an ordinary `stop` while the
  kernel works), is cleared only by a reboot, and the reboot is the maintainer's to trigger since other
  sessions share the host. Before asking, `bash tools/prereboot.sh` saves the oops, the modules and what
  holds them, and every session's files under `/tmp`; the session writes down which tree was last
  installed, its HEAD, and the suites pending, and runs nothing else against the device. After the reboot
  the suite that oopsed runs twice: a second oops is a bug to trace, and a clean pair is a symptom
  without its cause, said as such.
* What reaches a terminal after a machine dies is a fragment. The previous boot's log survives, `journalctl
  -b -1 -k`, with the registers of every oops in the cascade, and the faulting `pc` is resolved against the
  disassembly of the module that was loaded: the `Code:` line matches the build word for word, so it also
  proves which build crashed. A name in the trace is resolved and not read, since `Comm:` is the task's
  own `comm`, which a thread sets for itself, and a symbol is confirmed in `/proc/kallsyms`.
* An example arms real hooks on the host, and runs through `tools/watchdog.sh`, which stops it if the host
  loses the connectivity it had: one that cuts the network off cannot be stopped afterwards, since the
  command that would stop it has nowhere to be typed.
* A script written to the install path with `sudo tee` while `sudo` takes its password on stdin gets the
  rest of that stdin as the file and writes it empty, and running an empty script exits 0 and prints
  nothing, which reads as a clean run: the script is copied in with `sudo cp` and its size read.
