---
paths:
  - "**/*.c"
  - "**/*.h"
  - "**/Kbuild"
---

# Kernel C

The C of a project that mounts the harness runs inside the kernel, or loads what does, against the same
kernel: what Lunatik's reviews asked of it holds for every one, and `c.md` holds the rest of the C. What a
project adds beside this file, its runtime's contexts and its objects among them, is in its own rules.

## Execution contexts

| Context | Allocation | Lock | May sleep |
|---------|-----------|------|-----------|
| process | `GFP_KERNEL` | mutex | yes |
| softirq | `GFP_ATOMIC` | `spin_lock_bh`; `spin_lock_irqsave` with IRQs already off | no |
| hardirq | `GFP_ATOMIC` | `spin_lock_irqsave`, always | no |

* Code that may sleep never runs from softirq or hardirq, and a hook is read for the context it runs in
  before it is written: netfilter and XDP hooks run in softirq, a kprobe wherever the probed code runs,
  an interrupt handler included, and there a lock taken with interrupts on spins forever on one its
  own CPU holds.
* An object reached with IRQs already off, a table a kprobe handler writes, locks with
  `spin_lock_irqsave`: a bottom-half unlock there runs the pending softirqs inline, inside the probe.
* A guard keys on a property true by construction where it is enforced, never on a proxy that merely
  correlates: a netfilter hook number is none, since one hook runs in softirq or in process context by
  the path the packet took.
* Which CPU a callback runs on is the one it fires on and nothing ties a flow to one of them: state
  that must see a whole flow is shared, and what is per-CPU holds only what one CPU sees.
* A kernel thread polls for its stop request and gives the CPU up in its loop. `kthread_stop()` sets
  `TIF_NOTIFY_SIGNAL` before it wakes the task (`kernel/kthread.c`), so a wait that reads signals returns
  early; one that goes back to sleep without reading a signal, a lock a file operation or a kernel call
  takes among them, makes the thread unstoppable. A body that races another thread pauses once per slice
  of its running and not once per turn, which starves the race it is for.

## The kernel's answer first

* Before a mechanism is written over a kernel primitive, the kernel's own answer to the same problem is
  read, `Documentation/` for the family and the primitive's users under `lib/` and `kernel/`, and the
  commit body names the facility the shape was compared with, or the page that offers none: a reader
  that must block has SRCU, a walk that drops the lock has the contract the comment on
  `rhashtable_walk_enter` states, and a deferral of frees while readers sleep, written by hand, is SRCU
  again. `tools/checks/kernel-answer.sh` names a commit whose body carries no such comparison.
* An object kept past the code that lent it is compared resource by resource: each keeper the comparison
  reads, the kernel's own code that keeps such an object, is read for every resource the object carries,
  a device, a route, a conntrack entry, and the body names the line each has for each. #2099 read
  `nf_queue` and the socket receive queue for the device alone and dropped the copy's route, which
  `ip_frag_queue` keeps and those two force with `skb_dst_force`.
* A field beside an embedded kernel object is asked first what the object records: `hlist_del_init_rcu`
  leaves `pprev` NULL for `hlist_unhashed_lockless`, `list_del_init` leaves the node empty for
  `list_empty`, a `kref` carries its count and a timer answers `timer_pending`.
* A guarantee taken from the kernel is read in every implementation it dispatches the call to: a crypto
  algorithm's name resolves to the registered driver of highest priority, a hardware one included, so
  the check of a peer's point the generic `ecdh` driver makes is that driver's alone, and `hisi_hpre`,
  which registers `ecdh-nist-p256` too, makes none (#2448).
* A facility is looked up by what it calls as well as by its name: #1718 first refused `print` under the
  runqueue lock, reading that no release exports `printk_deferred`, where its callee, `vprintk_emit` at
  `LOGLEVEL_SCHED`, is exported in every release of the range, and the maintainer took that call in
  place of the refusal and of a buffer flushed from a worker.

## Hazards and refusals

* A hazard is refused before it is engineered around. Where a context makes an operation unsafe, the
  operation is refused in that context, and a context is made where none names it yet: a deferral, a
  queue or a worker that keeps the unsafe call working buys a capability, and is weighed as one against
  the refusal that makes the hazard unreachable.
* A prohibition and a capability are two things. Where the safe form of an operation needs a facility a
  later kernel adds, the code refuses the operation where the facility is missing and uses it where it
  exists, behind a version guard, and does not reimplement it: a copy of the kernel's answer is a
  mechanism every later change serves, and it outlives the releases it was written for.
* A refusal is written for the resource, not for the entry point that showed the hang: the matrix it is
  held to lists every route from the script to the lock or the call it protects, found by grepping what
  acquires it, and each route names its refusal or why it needs none. The routes are everything the path
  runs while it holds the lock, the code's own calls among them: a raise the dispatch logs is a printk
  under that lock.
* A guard in the core is for the honest mistake, the wrong object at an index, a size no binding can
  serve, a call that sleeps from a hook. The runtime's own bookkeeping, the registry, a class metatable,
  an object's `__gc`, is out of contract for a script that reaches into it, as one that spins in a hook
  is, and no guard closes that: a finding whose stimulus is such a script closes as not a defect.
  A change that puts a route out of contract reads the open issues filed on that route in the same
  breath, and relabels or closes with the reason the one whose stimulus the prohibition now covers.
* A primitive every class inherits, the lock, the allocator, the context check, is changed for the caller
  that needs it, in the arm that caller takes. Widening it to every arm because that is simpler is a
  contract change for the callers that were already correct, and it goes in the first line of the commit
  body, naming what moves.
* A bound on what every script shares, the kernel stack among them, is measured over the forms the tree
  ships a script in, and holds where the resource is spent and not where the bound is read: a recursion
  that consults nothing is outside it whatever the measurement showed.
* The core and its bindings are not shaped by a consumer or by an example. One that cannot be written, or
  that reaches what it needs through a channel no contract states, is evidence of a gap in the API, and
  what fills it is decided from what the binding is for.

## In the code

* A per-CPU access names the guarantee it has: `this_cpu_ptr` where preemption is off, which a kernel
  built with `CONFIG_DEBUG_PREEMPT` checks (`include/linux/percpu-defs.h`), `per_cpu_ptr` with an explicit
  id, and `raw_cpu_ptr` never to silence the check a preemptible caller would trip. A cast into an
  annotated address space or type, `__percpu` or `__bitwise`, carries `__force`, and a change that
  touches one is clean under `make C=1`: sparse models the annotation as an address space, as GCC 14 on
  x86 does for `__percpu` (`__seg_gs`), so a `void *` holding one is a warning here and a build error
  there.
* Large allocations use `kvmalloc` and are freed with `kvfree`, never `kfree`.
* An errno crosses the C code negative, as the kernel returns it, and is normalised once, where the
  language above the C sees it.
* A `pr_err` on a path a callback reaches is `pr_err_ratelimited`: a handler that logs per packet or per
  syscall is a printk storm the moment a script starts failing, and it competes with the log that would
  explain the failure.
* A guard on a kernel option that holds a whole unit and has no other arm opens the file below its header
  and doc comment, before `pr_fmt` and the includes: `IS_REACHABLE` and `IS_ENABLED` come from
  `linux/kconfig.h`, which Kbuild force-includes, so a unit that builds nothing reads nothing. One with an
  `#else` arm, a stub that refuses, comes after the includes that arm reads. #2385 and #2360 first opened
  theirs after the includes, and the maintainer asked of both. A unit that compiles to nothing passes the
  build, so the tree's build reads its objects for one that defines no symbol, on a cell whose options set
  what the guard asks for.
