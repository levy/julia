# Better builds and development cycles of the test project

Status: in work from 2026-11-22 to 2026-12-01, not complete. The owner,
2026-12-01: "wrap up what we have so far and make sure everything is
committed", and "another agent and plan takes over fromhere". So no step of
this plan starts after that day unless the owner says so. The section "The
state at the handover" gives the state. This plan took over the open steps of
`compiler-server-on-julia-master.md` (Step 12 T4 and Step 13) and its open
defects.

## The state at the handover (2026-12-01)

**Where the work is.** Each tree is clean. The three branches are pushed
(the owner, 2026-12-01: "push the three branches"): `test-project-builds` to
`projectured/CompilerServer.jl`, and `merged-next` and `pr-linked-products`
to `levy/julia`. A later commit needs a new word of the owner before its
push.

| what | folder | branch | commit |
|---|---|---|---|
| the package | `/home/projectured/workspace/CompilerServer.jl-test-project` | `test-project-builds` | `74d817a` |
| this plan | `/home/projectured/workspace/julia-merged-next` | `merged-next` | the commit of this section |
| the Julia of the package | `/home/projectured/workspace/julia-compiler-server` | `pr-linked-products` | `d7634dd080` (1.15.0-DEV.911) |

- The design document is `docs/architecture.md` of the package. The numbers
  of now are in `STATUS.md` of the package folder, which git does not track.
- The tests use the depot `/var/tmp/julia-compiler-server-depot`. It stays
  with the Julia tree.
- The scripts of the probes of the sections 11.6 and 11.7 are in `docs/probe`
  of the package. Older text of this plan names them in
  `/var/tmp/cs-probe-pages`, which is removed.
- The first build of projectured of the last measure stays: the worktree
  `/home/projectured/workspace/projectured-julia-sn` (a detached commit
  `2bea48e98` of 2026-11-24) and `/var/tmp/projectured-julia-sn-depot`
  (5.8 GB; its folder `command` holds the image). The parts X4 and Z7 and
  the wrappers `pg_big.sh` and `pg_start.sh` of `docs/probe` use them. A new
  first build of projectured takes about 28 minutes in a job of 30 GB.
- No job runs. No other work folder of this plan is left under `/var/tmp`:
  a run of a gate makes its work folder again.

**The steps that are done:** S1, S2, SP, SD, SE, SS, SU, SN, SW.

**What works today**, on the small test project (`bench/` of the package):

- `executable_build` gives the executable for the sources of now in one of
  four ways: the first build, a file of changes beside the image, nothing,
  or a whole image (from the image of before, or from the sources).
- `julia -m CompilerServer run <store> --project=<dir> -- <arguments>` makes
  that build for a project and then starts a plain Julia process with the
  image (step SZ). A package of the project loads no package file, and the
  process has the edits.

**The checks, and how to run them.** Each one runs in a `bounded-run` job
with 13 GB and 6 cores, with `JULIA_DEPOT_PATH=/var/tmp/julia-compiler-server-depot:`
and the Julia of the package, from the folder of the package. All four passed
on 2026-12-01 (13:32 to 14:00) at `a8cd072`.

```
julia --startup-file=no --project=. test/runtests.jl
julia --startup-file=no --threads=1 --project=. test/gates/project_run.jl <work dir>
julia --startup-file=no --threads=1 --project=. test/gates/executable.jl <work dir>
julia --startup-file=no --threads=1 --project=. test/gates/changes.jl <work dir>
```

**What is open, and what each part waits for.**

- SZ, part Z7: one test function of projectured in a process that starts
  with the image, before and after an edit. It waits for the word of the
  owner that the machine is free. It needs an application with the test
  packages and a first build in a job of 30 GB.
- SZ, a gap: a build for sources that did not change after the last file of
  changes makes that file again (0.86 to 1.0 s on the small test project;
  a file of changes took 6.8 s on projectured). The question to the owner,
  whether to design a skip, has no answer.
- SZ, later parts with no design: a first build that makes only the image;
  a package file for a package that is not in the image; the package files
  of the first build as the base (option 2 of the owner).
- SX, the parts X4 and X5: the second measure on projectured. On hold by the
  word of the owner (2026-12-01: "this should wait").
- SY: the part Y4 needs a job of 13 GB. The two designs of section 11.6 (the
  check of the written pages; a name that leaves an export line) are not
  built, and a build needs the approval of the owner.
- ST, the part T2, and S6, the part R4 (the guard of the harness on a quiet
  machine).
- S3, S4 and S5 have no mark. S3 and S4 hold facts that the work found.
  S7 to S11 did not start.
- The idea of the owner to change a package file in place: the owner put it
  aside (2026-12-01), with no design and no probe.

**The rules of the owner that the work kept.** The IDE builds move to this
package only when it is better than the merged branch in every way
(2026-11-22). A build does not refuse: it falls back to the slow correct way
(2026-11-24). A new change of Julia needs the decision of the owner first.
A process of this package that stays with about 4 GB resident is too much
(2026-11-25). The section "Notes for the work" at the end has the rest.

## The request

The owner, 2026-11-22:

> Make building better by optimizing these goals simultaneously:
> - maximise parallel agent build throughout
> - minimise single user initiated build time
> - maximise use of fast incremental reactive
> - minimise use modified Julia, modifications should be simple and few to allow PRs
> - use separate compiler server package for incremental and reactive compilation
> - minimise binary differences between incremental and plain build for binary executables and package binaries
> - minimise binary executable size
> - minimise package binaries size
> - maximise coverage of precompile workload for real use
> - minimise binary startup time, aim for less than 100ms
> - minimise screen refresh time, aim for less than 30ms
> - minimise compilation during application use
> - minimise automatic test selection for changes during development
> - minimise test build time
> - minimise test duration but aim for correctness
> - minimise development cycle time, change, build, test, repeat
> - minimise peak memory consumption during build
> - maximise CPU utilisation during build
> - maximise parallel build throughout
> - minimise application memory consumption due to compiled stuff
> - maximise testing of features and performance guards
> - imitate whole development lifecycle, worktrees, initial build, changes, incremental builds, rebuilds, starts, etc.
>
> Note these goals can be in conflict, so search for the best balance.

And: "let's focus on our test project first and ignore projectured for some
time. We need to make building and development cycle better for the test
project first in every possible way."

So the scope is the generated project of `bench/` in CompilerServer.jl, with
the tools that build it: CompilerServer.jl and the Julia branch
`pr-linked-products`. Projectured is out of scope until the owner says
otherwise.

The owner, 2026-11-23, on where this work must end:

> I expect this work to lead to a final result where an incremental small
> change in a large project like projectured or omnet can be written into an
> executable binary or package binary within seconds just like the merged
> branch of the Julia repo could do that. We will work until we reach that
> goal. But until then, let's focus what we are doing now.

So the test project stays the scope of this plan, and each step is judged by
whether it moves toward that end: the build of a small edit must lose its fixed
cost (a new process for each package file, a whole PackageCompiler run for each
executable).

The owner, 2026-11-23 at noon, when I asked which way to take for the second
pass of an executable build (110 s after an edit, 72 s for stock):

> what? we want to have a reactive incremental compiler which produces
> binaryes in a few seconds not 100 seconds. we should go that direction

So the order of the steps changes. S6, the reactive cycle, is the next step,
and its target is seconds from an edit to the package files and to the
executable of the test project. The open items of S3 and S4 (the second pass,
the size of the image, the rest of the first build) wait: they tune builds
that take a minute. The owner also asked for a file with the current numbers
(times, memory), open in the editor: `STATUS.md` in the CompilerServer.jl
worktree, not tracked.

The owner, 2026-11-24, to the question "Do I try projectured on the new Julia
with CompilerServer.jl next (a first build and one edit, as a measure only)?":

> Yes, try projectured, as a measure only

So a measure on projectured is in the scope (step SP). The move of its builds
is not: they stay on the merged branch until CompilerServer.jl is better in
each aspect.

The owner, 2026-11-24, a goal for both products:

> as a goal we should make the build (both executable binary and package
> binaries) such that they don't refuse, if they can't build the incremental
> way, they just build the non-incremental way, no?

So a build does not refuse an edit. When the incremental way can not carry an
edit, the build does the non-incremental way by itself, and its result is the
same product. Where this stands on 2026-11-24:

- The package files: the writers do not refuse. A writer builds each stale
  package again and takes the machine code that the store holds.
- The executable by the file of changes: the process answers "whole image" for
  an edit that the file can not carry (a global variable, `using`, `import`,
  `export`, a new module, a statement with a state). The command that then
  writes the whole image by itself is not built.
- The apply in a loaded process: it refuses an edit that it can not apply in
  place (12 of the 55 edit cases of the gate). The caller must then load the
  project again; no command does that by itself.

## What exists, and what we measured

The mechanisms:

| mechanism | state |
|---|---|
| A store of parts, shared by all worktrees (a pool with versions, a manifest for each product, the cleanup) | works: a new worktree keeps all 1,603 parts and compiles none; two builds at the same time succeed |
| Writers of package files and of system images that take the machine code of each function from its part | work: the output equals the output of stock in each step |
| The identity of the code of a record: the interface of the callees that the code calls, the identity in depth of the callees that it inlined | works: an edit rebuilds only its parts (0 to 12 for most edits, 160 for lines that move) |
| Compile apart and install in a running process (the JIT path) | works in the tests; it does not check the identity of the code |
| A link of package files from stored pieces (Step 11, `link.jl`) | the linked file equals a whole build in every byte; with fixed object ids, two whole builds are equal |
| Fixed object ids (an option of the Julia branch) | two whole builds are equal in every byte; about 3 % more write time |
| The harness: the generated project, the scenarios, the guard against stock (`bench/`) | 129 checks pass; the gaps have names and bounds |
| The Julia branch `pr-linked-products` against master `2aa7c9fd5b` | 18 files, 1,241 lines added and 41 removed, 20 commits (3 of them are PR #63150) |

The measures (the small project: three packages in a chain, about 1,100
functions; 4 cores; one run of each step). A time is the wall time of the
package writes of one step:

| measure | stock | parts |
|---|---|---|
| a writer of GenLow (about 530 functions), 0 new parts | 0.91 s to 0.94 s | 0.79 s |
| the LLVM work in that writer | 0.24 s (0.9 s CPU on 4 threads) | 0.005 s |
| the provider in that writer (the check of the parts, the table) | none | 0.13 s to 0.29 s |
| an edit of a comment (three writers) | 2.92 s, CPU 5.11 s | 2.70 s, CPU 2.81 s |
| an edit of the body of a leaf function | 2.94 s | 3.05 s (12 new parts) |
| lines that move | 3.05 s | 3.25 s (160 new parts) |
| the first build (an empty store) | 3.89 s | 6.57 s |
| a new worktree | 3.89 s | 3.60 s |
| the `.so` of GenLow | 300,168 bytes | 643,696 bytes |
| the `.ji` of GenLow | 2,217,055 bytes | 0.2 % more |

The open defects and gaps:

- The image of parts is not equal in bytes to the whole build of parts (seen
  in the system image gate: 275.3 MB against 269.5 MB). No guard compares
  these bytes.
- The image of a system image holds the provider module and its tables
  ("CompilerServerParts" 1,073 times).
- The `.so` files are 2.1 times as large as stock: the part symbols are
  exported, and the unwind tables and the symbol table are larger.
- A writer still compiles 12 to 33 methods of Serialization with the JIT (30 ms
  to 100 ms).
- A backtrace in a worktree names the files of the worktree that compiled a
  part first.
- `install_apart` does not check the identity of the code.
- The project has no tests, no executable, no session of use and no frames, so
  10 of the 22 goals have no measure yet.

## Where the time of a cycle goes

A writer of a package file does these things in order:

1. It starts a Julia process.
2. It loads the package files of the dependencies.
3. It evaluates the source of the package: it parses and lowers the code and
   defines the methods and the types.
4. It runs the workload, or compiles the recorded list of calls.
5. It infers the code.
6. LLVM optimizes the code and makes the machine code.
7. It serializes the objects, links the image and writes the files.

Parts skip only item 6, which is about a quarter of a writer of GenLow. An edit
in GenLow makes GenMid and GenApp stale too (the rule of Julia), so each edit
pays three writers, each with items 1 to 7. So the next large gains must skip
work at a higher level:

| lever | what it skips | state |
|---|---|---|
| machine code from parts | item 6 | built |
| inference results from records | item 5, and most of item 4 | not built (the idea "the provider runs before inference") |
| a resident server that keeps the worktree loaded | items 1 to 3 for the cycle, and the writers until the products are needed | a server exists in CompilerServer.jl, not joined with the store |
| a package file reused whole, by the content of its inputs | items 1 to 7 for an unchanged package in a new worktree | not built; Julia rejects a file whose sources have another path |

The time of items 1 to 5 and 7 is not measured apart yet. Step 1 measures it,
and the order of Steps 4 to 6 can change with those numbers.

## The conflicts, and the balance that I propose

| conflict | the balance (my proposal) |
|---|---|
| fine reuse (one part for each function) against small products and bytes close to stock | the store keeps one part for each function; the product packs the parts as stock packs one module: hidden symbols, no extra names, compact unwind tables. The size bound is stock plus a small named gap |
| equal bytes against stock, or against our own whole build | an incremental product equals our whole build in every byte (a hard guard); against stock, the content is equal and the byte difference is measured and kept small |
| more precompiled code (coverage, no compilation in use, short frames) against size, build time and memory | a recording of the session of use decides what is precompiled; only what a recording shows goes in |
| fewer Julia changes against speed | the Julia changes stay in four themes, each one a small PR; the speed comes from the package (the store, the server, the reuse of inference) |
| parallel agents against the build of the single user | agents run at a lower CPU weight, inside the 48 GiB total; the build of the user gets a memory reserve and the cores first |
| fewer tests for each change against correctness | the tests are selected by what each test ran; the full suite runs before a land; the edits of the harness check that the selection misses no failure |
| a fast first build against one part for each function | a first build with an empty store must not be slower than stock: either the emission gets as cheap as stock, or the first build is a stock build and the parts come after it |
| the peak memory against the CPU use | many small writers in parallel, and the emission threads inside the budget; the store is on disk |
| a short start of the executable against a large image | one image for the executable, with only what the recording needs; the time of the start is measured part by part |

## Proposed decisions

These are my proposals. With the approval of the plan, they are decisions.

- **PD1.** The test project is the reference for every goal: a change of the
  build tools lands only when the guards of the test project pass.
- **PD2.** Each goal has a measure with a definition, a guard against stock,
  and, where stock is still better, a named gap with a bound.
- **PD3.** An incremental product equals our whole build in every byte. Against
  stock, the content is equal (the same method instances with code, the same
  machine code for each function where the layout allows it), and the byte
  difference is measured by kind.
- **PD4.** Reuse at the highest level that holds: a whole package file, then the
  inference results, then the machine code.
- **PD5.** Two ways into the store: the resident server for the cycle of the
  user, and batch writers for agents and full builds. Both write the same
  parts.
- **PD6.** The store keeps one part for each function; the products pack the
  parts close to the size of stock.
- **PD7.** The Julia changes stay in four themes, each one a small PR: A
  reproducible code, B compile and install apart from load, C writers that take
  code from parts, D definitions as parts and a link. A new hook needs a reason
  in this plan and a decision of the owner. No issue and no PR is opened (D12).
- **PD8.** Tests are selected by what each test ran; the full suite runs before
  a land.
- **PD9.** The application of the test project precompiles what a recording of
  its session of use compiles; the start, the frames, the compilation in use
  and the memory are guards.
- **PD10.** Agents run at a lower CPU weight than a build of the user, inside the
  total of `bounded-run` (48 GiB, the owner 2026-11-22), with a reserve for the
  user.

## The measures

Each measure runs on the generated project, for stock and for our build, in
`bench/`; `measures.jl` holds its definition.

| goal | measure | first target |
|---|---|---|
| parallel agent build throughput | the cycles (edit, build, selected tests) that N worktrees finish in one hour, N = 2, 4, 8, inside the budget | above stock for each N |
| single user build time | the wall time of the build of one worktree after an edit, alone and while N agents run | below stock in each scenario |
| use of the fast incremental way | the share of the functions whose code comes from the store or the server, and the share of the cycles that need no writer | measured; no bound yet |
| modified Julia | the lines that differ from master, by PR theme | each theme one small PR |
| a separate compiler server package | the logic outside Julia: all but the hooks | each mechanism is in CompilerServer.jl |
| binary differences | the bytes that differ between an incremental product and our whole build (package files and the executable); the difference against stock, by section | 0 bytes; against stock, measured |
| executable size | the bytes of the executable and its image | within stock and a named bound |
| package binary size | the bytes of the `.ji` and `.so` files of each package | within stock and a named bound |
| coverage of the workload for real use | the method instances that the session of use compiles with the JIT in the executable | 0 |
| startup time | the median wall time from the start of the executable to its first line, of 10 starts | below 100 ms, and not above stock |
| screen refresh time | the time of each frame of the frame loop, the first and the 99th percentile | below 30 ms, the first frame too |
| compilation during use | the count and the time of the JIT compilations in the session of use | 0 |
| automatic test selection | the tests that run for each edit, of all; the failures that the full suite finds and the selection misses | fewer than all; 0 missed |
| test build time | the wall time to make the test environment ready after an edit | below stock |
| test duration | the wall time of the selected tests, and of the full suite | below stock |
| development cycle time | the wall time from the save of an edit to the end of the selected tests | below stock in each edit |
| peak memory during build | the largest resident size of one build process, and the sum over the processes at the same time | below stock |
| CPU use during build | the CPU time over the wall time and the cores of the job | above stock |
| parallel build throughput | the builds that N worktrees finish in one hour | above stock |
| application memory from compiled code | the resident size of the executable at its first line and after the session of use | not above stock |
| tests of features and guards | the goals with a guard, the gaps with a name and a bound | all 22 goals |
| the whole life cycle | the scenarios of the harness | each scenario of Step 1 |

## Steps

- [x] **S1. The test project covers the whole life cycle, and each goal has a
      measure.**
      - The generator makes a test suite for each package (a test set for each
        unit, with the expected values that it knows), an executable of GenApp
        (with stock PackageCompiler, and with our build), a session of use
        (calls that the workload makes and calls that it does not make), and a
        frame loop (a frame is computed from a state, many times).
      - Kinds of code for deep inlining, and the medium size (about 5,000
        functions).
      - The scenarios: the first build, each edit and its taking back, a new
        worktree, another commit, N worktrees at the same time (N = 2, 4, 8),
        the build of the executable after each edit, the starts, the session of
        use, the frames, the full test suite and the selected tests.
      - A breakdown of the time of each writer into items 1 to 7 above, for
        stock and for parts.
      - Gate: one run gives the table of the measures above, for stock and for
        our build, with the definition of each number.
      Facts found in the work (CompilerServer.jl worktree
      `CompilerServer.jl-test-project`, branch `test-project-builds`, commits
      `177cc63`, `24aa3f9`):
      - The items of a writer (`bench/phases.jl`; medians of 3 runs, 4 cores;
        parts with 0 new parts; in s):

        | item | GenMid stock | GenMid parts | GenLow, no workload |
        |---|---|---|---|
        | process start | 0.066 | 0.066 | 0.069 |
        | load of the dependencies | 0.121 | 0.124 | 0 |
        | source and workload | 0.523 | 0.522 | 0.487 |
        | provider | 0 | 0.140 | 0 |
        | LLVM of the image | 0.246 | 0.012 | 0.250 |
        | rest (selection, serialization, link, write) | 0.139 | 0.124 | 0.113 |
        | total | 1.093 | 0.987 | 0.919 |

        For GenLow, parts are slower than stock (0.943 s against 0.933 s): the
        load of CompilerServer in the writer costs 0.116 s.
      - The workload adds only 0.02 s to 0.03 s, and with no workload the image
        still has 362 of its 370 compiled functions: `report1` to `report8`
        take no argument, so the writer compiles them and their callees
        anyway.
      - The item "source and workload" is mostly JIT compilation: a normal
        process that loads GenLow from its source takes 0.47 s, of which 0.375
        s is compilation of 274 methods with the JIT. The cause is the code
        that runs at the top level: the constants (`Dict`, `IdDict`,
        comprehensions over the types of each unit), the calls of the macros.
        So the largest cost that is left in a writer, in the tests and in use
        is the JIT, and the levers of S5 change: a code provider for the JIT
        (ask the store before a method compiles) would remove it in each of
        them. It needs one small hook in Julia; the decision point of S5
        holds.
      - The session of use and the frames compile 270 methods with the JIT
        from package files, and 23 in the executable, with stock and with
        parts: the workload does not cover the use (S8).
      - The executable (GenApp, small, 8 cores, one build each): stock 75.0 s
        for the first build and 70.6 s after an edit, image 188,551,856 bytes,
        app folder 860 MB, start 80 ms; parts 241.6 s for the first build and
        60.3 s after an edit, image 291,769,512 bytes, start 101 ms. The larger
        image of parts costs about 20 ms of start, so S3 is also start-time
        work. The build of the executable is the largest cost of a cycle that
        needs it.
      - N agents (each makes a worktree, edits a leaf function, builds and runs
        the tests; cycles in an hour on 8 cores): stock 1,103, 1,891 and 2,835
        for 2, 4 and 8; parts 1,074, 2,059 and 3,719.
      - The gate run (2026-11-22, `24aa3f9`, small, 8 cores, one run of each
        step, `--executable some --agents 2,4,8`, 190 checks pass;
        `bench/report.jl`, the medians over the steps of each group;
        `bench/measures.jl` defines each number):

        | goal | stock | parts | parts/stock |
        |---|---|---|---|
        | the build of an edit, wall s | 2.86 | 2.54 | 0.89 |
        | the build of an edit, CPU s | 5.01 | 2.80 | 0.56 |
        | the build of an edit, CPU use | 0.22 | 0.13 | 0.60 |
        | the build of an edit, peak MiB of one writer | 338 | 355 | 1.05 |
        | the first build, wall s | 3.70 | 5.36 | 1.45 |
        | the cycle of an edit (build and full tests), s | 3.49 | 3.18 | 0.91 |
        | the full test suite, s | 0.62 | 0.65 | 1.05 |
        | the package files, `.ji` bytes | 6,712,819 | 6,723,507 | 1.00 |
        | the package files, `.so` bytes | 922,200 | 1,989,024 | 2.16 |
        | the session of use from package files, JIT compilations | 270 | 270 | 1.00 |
        | the first frame from package files, ms | 11.47 | 10.95 | 0.95 |
        | the slowest frame from package files, ms | 28.11 | 21.42 | 0.76 |
        | the session from package files, peak MiB | 369 | 377 | 1.02 |
        | the executable, first build s | 74.83 | 241.02 | 3.22 |
        | the executable, build after an edit s | 70.59 | 59.83 | 0.85 |
        | the executable, build peak MiB | 5,596 | 4,886 | 0.87 |
        | the executable, image bytes | 188,551,624 | 291,731,608 | 1.55 |
        | the executable, app folder bytes | 860,064,529 | 963,244,513 | 1.12 |
        | the executable, start ms | 80.0 | 101.4 | 1.27 |
        | the executable, JIT compilations in use | 23 | 23 | 1.00 |
        | the executable, first frame ms | 11.82 | 11.59 | 0.98 |
        | the executable, peak MiB | 367 | 377 | 1.03 |
        | 2 agents, cycles in an hour | 1,048 | 1,080 | 1.03 |
        | 4 agents, cycles in an hour | 1,925 | 2,062 | 1.07 |
        | 8 agents, cycles in an hour | 2,943 | 3,801 | 1.29 |
        | 8 agents, the longest build s | 6.94 | 4.53 | 0.65 |

        Goals with no measure in the run yet, each in its own step: the byte
        difference between an incremental product and a whole build (S2), the
        selection of tests (S7), the build of the user while agents run (S9),
        and the lines of the Julia changes (S10; now 18 files, 1,241 lines
        added, 41 removed).

- [x] **S2. An incremental product equals the whole build in every byte.**
      - A guard compares the bytes of each package file and of the executable
        with those of a whole build of the same sources, in each scenario.
      - Find and remove each difference: the provider module in the image, the
        order of the code, the versions of the parts, the build ids.
      - A comparison of content against stock: the method instances with code,
        and the machine code of each function; the byte difference by section.
      - Decision point: if the writer with parts can not give equal bytes, the
        products are made by the link of Step 11. I report it, and the owner
        decides.
      - Gate: 0 bytes of difference in each scenario; the difference against
        stock is reported by section.
      Facts found in the work (CompilerServer.jl `4e299b7` to `1ec2a8a`, Julia branch
      `e2c61fc4af` to `dde6b68e60`):
      - All writers run with `--deterministic-object-ids=yes`; with no fixed
        ids, no two builds can be equal. A file names the path of its depot,
        so the builds that are compared write into one depot.
      - Two whole builds with parts are equal in every byte (all six files
        of the test project): the parts are in the order of the list of the
        writer, and the build id of each file comes from its content. Two
        stock builds differ in 39 kB to 46 kB of each `.ji`, from their random
        build ids.
      - F2 and F5 are in the Julia branch (the owner approved them). The call of
        the provider leaves no trace in the image: the roots that its code
        makes get no tag of the package, the code that it infers is no new code
        of the package, and its objects get provisional ids that the table does
        not record. The writer of a package file loads the provider by name at
        exit (`jl_set_code_parts` with `(package id, function name,
        arguments)`), so a package file with parts requires only the modules of
        stock. The writer must get the very object that the prelude keeps (an
        element of an array): a tuple gets a new box at the `ccall`, and the GC
        freed that box before the writer called it.
      - With F2 and F5, a rebuild (each part held) differs from a whole build in
        about 40 kB of each `.ji` (before: 830 kB, 97 kB and 534 kB). F6 (the
        search): the extra types are gone. The rest is one byte in each of 8
        `UnionAll` types of GenLow. Upstream Julia (#63932, 2026-11-11) keeps
        three facts about the structure of a `UnionAll` in a hidden field when
        a caller asks for them, and the writer saves the field as it finds it.
        The emission of new parts asks one more fact. The build id of a file
        comes from its content, so it differs too, and the code of the file
        names the build id in each block of method roots.
      - The writer computes the three facts of each `UnionAll` before it saves
        them (`jl_unionall_compute_flags`, Julia branch `6f0e495eaf`; the owner
        approved it). `compilecache_with_parts` gives its writer
        `--deterministic-object-ids=yes` itself.
      - The guard (CompilerServer.jl `b71fb9f`): after each step of parts, the
        harness builds the same sources again with an empty store into the
        same depot and compares the six package files. The 21 steps in the
        first worktree are equal in every byte.
      - The 4 steps in other worktrees differed (a new worktree of the same
        commit, of another commit, and two at the same time; 38 kB to 513 kB of
        the six files). 841 of the 1,627 parts held the absolute path of the
        source folder of the worktree that compiled them in their line tables;
        the path was their only difference. The version of a part does not
        cover its object, so a new worktree took these parts with the path of
        the first worktree, and in worktree B some frames of `report1` and
        `pick1` (`Base.StackTraces.lookup`) named the files of worktree A. Most
        frames were right, because `lookup` builds them from the `DebugInfo`
        of the code instance when the code gives a statement index; 28 of
        2,036 frames came from the line table.
      - Way 1 of the decision (the owner approved it): a part names each source
        file of a package relative to the package (Julia branch `dde6b68e60`,
        CompilerServer.jl `c9fe441`). `jl_set_image_source_paths` registers
        prefix rewrites for the debug info of code for an image, and the writer
        with parts names each file of a loaded package `@<name>/<uuid>/<path
        in the package>`. `Base.fixup_package_path` maps such a name to the
        file in the folder of that package, and `Base.StackTraces.lookup`
        applies it to the frames from the line tables. A new setting of the
        part names (`source_names`) keeps the old objects out of use. Now the
        objects of a part are equal in each worktree, and a test checks that
        no object names the folder of a worktree and that the frames in another
        worktree name its own file.
      - With it, each of the 25 steps of parts, in each worktree, writes the
        bytes of a whole build of the same sources (`whole_bytes_differ` 0).
      - A defect of the harness, found here: a child process on Linux reports
        the peak of its parent as its own `Sys.maxrss()` when that is larger
        (a child of an 828 MiB parent reported 828 MiB; of a small parent, 224
        MiB). The session of use reported the peak of the harness process,
        which is larger when it measures parts, after stock: 415 against 380
        MiB. The session now reports its own peak (`VmHWM`): about 325 against
        323 MiB. The peak of a writer holds: the build process stays at 230 MiB
        or less, below each writer.
      - The report against stock (`bench/against_stock.jl`, on the run of
        `c9fe441`, small project, the base sources): both versions have machine
        code for the same 1,261 method instances; 496 have the same bytes, 320
        the same size, 444 are smaller with parts (38,115 bytes in all) and 1
        larger (16 bytes); the machine code is 295,941 bytes with stock and
        257,842 with parts. The `.ji` files are 3.7 kB larger each. The `.so`
        files of parts are 1,066,504 bytes larger (1,988,632 against 922,128),
        by section: the symbol tables `.symtab`, `.strtab`, `.dynsym`, `.dynstr`
        and `.gnu.hash` +744 kB, the unwind tables `.eh_frame` and
        `.eh_frame_hdr` +284 kB, `.bss` +17 kB (the slots of the parts),
        `.text` +13 kB, the debug sections -4 kB. These are the items of S3.
      - The executable is not compared in S2: its build process loads the
        provider, and a system image keeps each module that is loaded, so the
        image of a rebuild and of a whole build hold other provider tables. The
        comparison moves to S3, which takes the provider out of the image.
      - The names of the callees from the edges of the code instances, in place
        of the inference of the provider, left 91 functions without their
        parts and made a whole build non-deterministic: the inference stays.
      - The 63 tests pass; the harness (`--executable none --agents 2`) passes
        its 211 checks.
      - The harness found one more defect of its own in the full run: the build
        of the executable compiled the packages into the depot of the step, in
        its own environment and with no `.so` files, and the comparison took
        that newer `.ji` file. The build of the executable now takes a depot of
        its own (CompilerServer.jl `b657cc5`).
      - The gate run (2026-11-22, `b657cc5`, Julia branch `dde6b68e60`, small,
        8 cores, one run of each step, `--executable some --agents 2,4,8`):
        215 checks pass; each of the 25 steps of parts, in each worktree, is
        equal to a whole build in every byte. The goals (`bench/report.jl`):

        | goal | stock | parts | parts/stock |
        |---|---|---|---|
        | the build of an edit, wall s | 2.85 | 2.66 | 0.93 |
        | the build of an edit, CPU s | 5.00 | 2.89 | 0.58 |
        | the build of an edit, peak MiB of one writer | 339 | 349 | 1.03 |
        | the first build, wall s | 3.70 | 5.43 | 1.47 |
        | the cycle of an edit (build and full tests), s | 3.48 | 3.29 | 0.95 |
        | the package files, `.so` bytes (the first build) | 921,520 | 1,989,008 | 2.16 |
        | the session of use, peak MiB (its own) | 325 | 326 | 1.00 |
        | the executable, first build s | 75.9 | 239.1 | 3.15 |
        | the executable, build after an edit s | 70.4 | 59.8 | 0.85 |
        | the executable, image bytes | 188,578,848 | 292,041,640 | 1.55 |
        | the executable, start ms | 80.6 | 98.3 | 1.22 |
        | the executable, peak MiB (its own) | 232 | 277 | 1.19 |
        | 8 agents, cycles in an hour | 2,735 | 3,623 | 1.32 |
        | 8 agents, the longest build s | 7.59 | 4.68 | 0.62 |

        Against stock (`bench/against_stock.jl`, the same run): machine code for
        the same 1,261 method instances; 494 with the same bytes, 320 the same
        size, 446 smaller with parts (38,060 bytes) and 1 larger (16 bytes).
        The `.so` files of parts are 1,067,488 bytes larger, by section: the
        symbol tables +744 kB, the unwind tables +284 kB, `.bss` +17 kB,
        `.text` +13 kB. The peak of the executable is now its own (`VmHWM`):
        with the larger image of parts it is 19 % above stock, an item of S3.

- [ ] **S3. Small products.**
      - The image does not hold the provider or its tables.
      - The executable of a rebuild equals that of a whole build in every byte
        (from S2): the guard of the bytes also compares the executable.
      - The part symbols are hidden (the emission in the Julia branch, and a
        lookup of the install that finds hidden symbols); the unwind tables and
        the symbol table get as small as those of stock.
      - Measure the choices for the executable: the level of debug
        information, and `--trim` where it keeps the session of use correct.
      - Gate: the package files and the executable are within the bounds of the
        size of stock that S1 sets.
      Facts found in the work (CompilerServer.jl `06736aa`):
      - The image of the executable of parts held the provider module
        `Main.CompilerServerParts` (190 methods) and its globals: about 158 MB
        by `Base.summarysize` (the table of the writer 102 MB, the caches of
        the type texts 24 MB and 18 MB, the part names 6 MB). The provider now
        empties its caches at the end of its call (`apart_forget_caches!`):
        the image is 244,890,768 bytes (before: 292,041,640; stock
        188,578,848), the start to the line `ready` 87.3 ms (before: 101.6 ms;
        stock 80.8 ms), its own peak 263 MiB (before: 295; stock 250).
      - A system image saves the storage of the root task (`root_task->tls`)
        and restores it at load. So the table, which the writer needs until it
        has saved the image, was still in the image there (`Base.roottask` held
        about 60 MB by `Base.summarysize`).
      - The writer copies the bytes, the paths and the names of the table when
        it gets it; after that it needs only the Julia objects of the slots,
        until it saves the heap, and the image saves these objects anyway as
        the values of its slots. A probe (not committed): codegen gives the
        table of a native code (`jl_get_llvm_code_parts`), and
        `jl_create_system_image` roots it in its own frame until the image is
        saved; the provider keeps nothing (5 files, about 25 lines). The
        executable (a whole build, because a new system image of Base gives new
        part names): the image is 230,698,912 bytes, its heap 163,796,688
        (stock 153,741,920), the start 84.5 ms (stock 81.6 ms), its own peak
        258 MiB (stock 250), and its output is that of stock. The 63 tests
        pass.
      - Left in the heap, about 10 MB: the entries of the dispatch caches from
        the work of the provider (the method table is about 15 MB larger by
        `Base.summarysize`), the code of the provider (190 methods and 819
        specializations), and 7,676 more method instances. Left in the file:
        the symbol tables, the unwind tables and the debug information of the
        parts.
      - The owner approved the probe: Julia branch `0e707a7430`, CompilerServer.jl
        `b09342c`.
      - The dynamic symbol table of the image held 136,581 symbols of parts
        (48,378 functions and 88,203 slots; stock: 8 symbols), because the part
        symbols were protected. And each of the 25,046 objects of the parts had
        its own copy of the 7 helpers of 16-bit floats that codegen adds to each
        module (`injectCRTAlias`, internal): 175,000 local functions, each with
        a symbol and an unwind entry. Each object had its own `ccall` slots too
        (8,556 against 809).
      - A probe (not committed, 2 files): the functions and the slots of a part
        are hidden, and `jl_install_objects` looks them up among all symbols of
        its JITDylib; the 7 helpers are `linkonce_odr`, hidden and in a COMDAT
        group where the format has groups, so the link keeps one copy. The
        install already finds the code that a process has through its code
        instances (`apart_existing_address`), not by `dlsym`.
      - With it, on the same system image of Base (GenApp, small, whole builds):
        the image is 211,016,944 bytes (stock 188,590,976; before the probe
        230,698,912), 8 dynamic symbols, the start 85.4 ms (stock 80.8 ms), its
        own peak 232 MiB (stock 228 MiB), and its output is that of stock. The
        three `.so` files of the packages are 1,014,816 bytes (stock 915,304;
        before 1,989,008); their unwind tables and dynamic symbols are those of
        stock, and their `.text` is 60 kB smaller. The 63 tests pass, and the
        harness (`--executable none --agents 2`) passes its 211 checks.
      - Left in the image against stock: the heap +10.5 MB (`.ldata`: the code
        of the provider and the entries of the dispatch caches of its work),
        `.symtab` and `.strtab` +5.6 MB (154,303 symbols against 65,488: the
        local symbols of the functions and slots of the parts), the debug
        information +4.5 MB (a compile unit for each part), `.rela.dyn` +1.4
        MB and `.bss` +0.8 MB (the slots of the parts).
      - The owner approved the probe: Julia branch `67820a0472`.
      - The start scales with the heap of the image: in 10 loads of each image
        (`perf`, 20 kHz, `julia -J <image> -e ""`), parts take 7 % more samples
        than stock, +7.6 % in the kernel (page faults, 57 % of all) and +5 % in
        `jl_read_reloclist` (25 % of all); the heap is 6.8 % larger. The
        dynamic loader takes 0.07 ms in both. So the start reaches stock only
        when the heap does.
      - What the heap holds more (a census of the objects that the roots reach;
        it counts 6.6 MB of the 10.5 MB): 17,528 method instances that stock
        does not have, with their tuple types (19,510 more `DataType`s, 23,988
        more `SimpleVector`s, 5,345 more `Type{T}` kinds). 9,887 of them are of
        Serialization and 3,828 of Base, with no code instance: dispatch made
        them, for one `Type{X}` value each (for example
        `serialize(::Serializer{IOBuffer}, ::Type{GenApp.Counter6})`). The
        provider writes its records with Serialization, reads them back in a
        rebuild, and checks that each value of a new part reads back equal
        (`apart_round_trip`); on this Julia each `Type{X}` value has a kind of
        its own (`Core.TypeEgal{X}`), so each gets its own specialization of
        `serialize`, `deserialize`, `sertag` and others. Most of the other
        method instances have code that the provider made in its run (1,833
        inferred ones of Base), and the provider module has 190 methods.
      - Decision point (the owner decides):
        1. The store writes its records in a format of its own, with no
           Serialization: a type as its text or key, by code with no
           specialization for each type (a new format of the store). This also
           takes the JIT of Serialization out of each writer that makes new
           parts. Then I measure what is left.
        2. A Julia change: the writer of a system image leaves out what the
           provider made (the method instances and the code instances of its
           call, their cache entries, and its module). A larger change in
           several places of the writer.
      - The owner chose way 1 (CompilerServer.jl `9b6e724`, store format 4).
        The records and the manifests are only written and read by this
        package; the writer of a product only gets the table and the objects.
        `codec.jl` takes each value with `@nospecialize` and passes values only
        to builtins and to functions with `@nospecialize`: one specialization
        for each kind of value. A type is its structure (the reference of its
        type name and its parameters; `Type{X}` of kind `TypeEq` and
        `Core.TypeEgal{X}` each with a tag, because signatures of method
        instances hold the second kind); the wrapper of a type name reads back
        as that very object, because a `UnionAll` is not interned and an image
        saved a copy as another object (the rebuild then differed in 550 kB of
        each `.ji`); a struct is its type and its fields. A test set checks the
        kinds of values, the same bytes, the identity of a wrapper, and no new
        specialization for more type values. The package no longer loads
        Serialization.
      - With it: the 158 tests pass; the harness (`--executable none --agents
        2`) passes its 211 checks, each step equal to a whole build. The build
        of an edit takes 2.53 s (stock 2.85 s; before 2.57 s), its CPU 2.70 s
        (stock 4.99 s), the peak of one writer 331 MiB (stock 340 MiB; before
        347 MiB), the first build 4.96 s (stock 3.69 s; before 5.43 s), the
        cycle of an edit 3.15 s (stock 3.46 s), 2 agents 1,127 cycles in an hour
        (stock 1,109). The executable (a whole build on the same Julia as
        stock): the image 206,811,256 bytes (stock 188,590,976), its heap
        159,683,880 (stock 153,743,728), the start to the line `ready` 79.6 ms
        (stock 81.2 ms; medians of 7), its own peak 228 MiB (stock 228 MiB), its
        output that of stock, its first build 217.1 s (before 243.1 s).
      - The executable of a rebuild (the same store, the same folder) differs
        from that of a whole build: its image is 148 kB smaller, and 113 MB of
        its bytes differ. Two stock builds differ in 1,454,103 bytes of the
        image, and in 66 bytes with `--deterministic-object-ids=yes`; the build
        of an image with parts now has that option too (CompilerServer.jl
        `0e1058b`), and the difference stays. The cause is the provider in the
        build process: the image keeps what its run made, and that depends on
        whether it emits new parts or checks held ones. Against stock the image
        holds 3,797 more method instances (before the format of our own:
        17,528) and about 3.3 MB more objects by the census: Base code inferred
        for the types of the provider (1,726 inferred instances), its 190
        methods, and 167 instances for one type value each.
      - Decision point (the owner decides): the executable equals a whole build
        only when its image holds nothing of the provider. That needs a Julia
        change: the writer of a system image leaves out the provider module
        with its methods, and the method instances, code instances, cache
        entries and types that only the provider made. The other way: the
        image keeps the provider, and the comparison of the executable is a
        named gap.
      - How the writer filters already (read 2026-11-22): it asks the compiler
        for the code instances of the image before it calls the provider, saves
        for each method instance exactly those (`jl_rewrite_mi_caches`,
        upstream), and gives each other method instance an empty cache; a type
        of a type cache and a backedge are saved only when something else needs
        them. One more pruning exists only for `--trim`
        (`jl_prune_method_specializations`): a method instance is saved only
        when something else needs it.
      - The experiment (CompilerServer.jl `78dfe0e`, no Julia change): the prelude
        loads nothing; the writer includes the files of the provider at its
        exit, after the selection. The image is 203,562,344 bytes for a whole
        build and 203,455,560 for a rebuild (stock 188,590,976), its heap
        157,811,744 (stock 153,743,728), the start 79.3 ms (stock 80.3 ms), its
        own peak 227 MiB (stock 228), its output that of stock; a whole build
        takes 205.5 s, a rebuild 54.7 s. Against stock the image holds 3,067
        more method instances in a rebuild and 4,100 in a whole build; all but
        35 have no code instance (shells from the run of the provider). 1,151
        are only in the whole build and 118 only in the rebuild: the byte
        difference of the two.
      - Left for an equal executable, each a small change of the Julia branch
        (the owner decides): 1. the pruning of `--trim` for each image with a
        selection, so no shell is saved; 2. no method that is newer than the
        selection (the methods of the provider); then the byte comparison shows
        what else the run of the provider changes.
      - The probe of the first change (the owner approved it; not finished, not
        in the Julia branch; kept as `docs/probes/weak-specializations.patch` of
        CompilerServer.jl, commit `6924e54`). It is not the small change that I
        expected:
        - With it an executable builds and runs; 2,623 method instances with no
          code go that the stock image also has; the image goes from 203.6 MB
          to 201.9 MB.
        - The entries of the dispatch cache still refer to the shells of the
          provider's run: 2,121 extra method instances stay in a rebuild and
          3,110 in a whole build. With the whole dispatch cache dropped (a
          measurement only: the image then starts with a cold cache), no method
          instance is only in the whole build, 33 are only in the rebuild, and
          the image is 195.1 MB. So the dispatch cache needs the same rule: an
          entry only for a method instance that the image has code for. It has
          its own structure in `src/gf.c`.
        - The pruning of `--trim` is not correct for an image that compiles
          more code when it runs: a build of Julia itself with the probe fails.
          A method that keeps no specialization got a copy of the shared empty
          vector (fixed in the probe); the second stage still crashes in
          `jl_specializations_get_linfo_`. The next step there is a debug build
          of Julia.
        - The Julia tree is back at `67820a0472` and builds; the 158 tests of
          CompilerServer.jl pass on it.
      - Decision point (the owner decides): go on with these Julia changes for
        an equal executable (a medium change, general, in the writer and in
        `src/gf.c`), or keep the comparison of the executable as a named gap
        and go on with the next steps. The executable already starts as stock
        and has its peak; its image is 203.6 MB against 188.6 MB.
      - The owner: add a log of what goes into an image, and hunt the byte
        equality down. The log (`--trace-image-objects=<file>`, Julia branch
        `137800835e`; a tool, not for upstream): a line for each object that the
        writer saves, with its place, its type, a name with no address and its
        referrer. `bench/image_log.jl` (CompilerServer.jl `c50f02d`) compares
        two logs and maps each byte that differs to its object.
      - What the log found, each in one comparison:
        1. A rebuild put copies into the slots of the parts: a value that a
           record holds reads back as a copy (1,722 expressions, 714 unions,
           323 `UnionAll` types, 308 type variables, 39 regular expressions).
           Now a new part resolves its slots from its record too
           (CompilerServer.jl `a6db749`). The rebuild then holds 651 objects
           that the whole build does not (before: 7,251).
        2. Two rebuilds, each with all its code from parts, differed in 131
           bytes. 6 were stored ids of empty memories that the provider's code
           made first: a permanent object stored an id from its address while
           the ids were frozen. 3 were build ids of modules made at run time,
           from the clock (the two modules of the build script of
           PackageCompiler and the module of the provider). Both fixed in the
           Julia branch (`459678ed26`, 38 lines, in the code of the fixed ids).
           1 was the temporary name of our prelude, now a name from its text in
           the store (CompilerServer.jl `0f160c1`).
        3. Now two rebuilds differ in 50 bytes, in 5 places: the build id note,
           two checksums, and the temporary path of the build script of
           PackageCompiler (a string and a symbol). Two stock builds differ in
           these too.
      - What is left between a whole build and a rebuild (the objects that only
        one image saves, of 1.63 million): 1,151 method instances only in the
        whole build and 110 only in the rebuild, 1,067 and 50 entries of the
        dispatch cache, 32 code instances only in the rebuild (held by the
        roots of the methods of the provider), and the vectors, memories and
        debug information below them. All of it is what the run of the provider
        makes: a whole build runs the emission, a rebuild runs the checks of the
        held parts.
      - Decision point (the owner decides) for that rest:
        1. The image is always written by a process that takes each part from
           the store. The reactive cycle of S6 gives that: the server compiles
           the new parts, and the writer of an image only takes parts. Until
           S6, a build that made new parts in the writer of an image can write
           the image once more (57.7 s more for the executable of the test
           project). No Julia change.
        2. Julia changes that leave out what the run of the provider makes: the
           method instances, the entries of the dispatch cache, the roots, the
           methods (the probe of the first one is not finished).
      - The owner chose way 1 (2026-11-22): "Yes, I hope that won't make the
        performance worse. Let's see".
      - Way 1 is done, with no change of Julia (CompilerServer.jl `4dc7a07`,
        `abaa8c1`; 166 tests pass):
        - `create_sysimage_with_parts` and `create_app_with_parts` run the
          build once more when the process that wrote the image made new parts
          (`apart_image_passes`).
        - A build of the code of the store made 128 parts again each time, so
          each build needed the second pass. The causes, found with debug
          lines of the provider: 100 parts had an edge to
          `Base.type_parameter(::Type{Type{T}})`, where `T` is the type
          variable of the wrapper `Type`, and a free type variable read back as
          a new object; 13 had the null address as a constant; the other 15 can
          serve no build (the literal `Dict` of an `@enum`, a `BigFloat`
          constant, a type of the module with no path of the build script of
          PackageCompiler, the method `Base.include` that Base deleted).
        - The format of a store (format 5) holds a type variable of a wrapper
          as that very object, and the null address.
        - The writer compiles a function itself when the newest version of its
          part was made from the same code and serves no build, or when the
          format does not hold the interface of the function: 17 of the 32,198
          functions of the executable. So a build of the code of the store
          makes no part.
      - The result (test project, small, 8 cores): the image of a whole build
        and the image of a rebuild differ in 50 bytes of 203,407,912, the same
        50 bytes as two rebuilds and as two stock builds (the name of the
        temporary folder of PackageCompiler). The guard compares the image of
        each executable step with a whole build and takes at most 64 bytes:
        218 checks pass. The four Julia changes that were planned for an equal
        executable (weak specializations, the rule for the dispatch cache, the
        correct pruning, no method newer than the selection) are not needed
        for it; `docs/julia-changes.md` keeps them as possible gains of size.
      - The cost (the harness, wall time of the build of the executable):

        | step | stock | parts | passes | new parts in the image writer |
        |---|---|---|---|---|
        | the first build | 76.6 s | 266.4 s | 2 | 32,197 |
        | after an edit of a leaf function | 70.5 s | 109.4 s | 2 | 17 |
        | the edit taken back | 70.9 s | 55.5 s | 1 | 0 |
        | a new worktree, the same commit | 75.8 s | 115.2 s | 2 | 3 |

        A pass with all parts held takes about 55 s. So the second pass costs
        about 55 s in each step that makes a new part in the writer of the
        image: the build after an edit is then 1.55 times stock.
      - Why the writer of the image makes new parts when the writers of the
        package files made theirs before:
        - The image has specializations that no package file has, from the
          workload of the executable. After the edit of a function that callers
          inline, the package writers made 5 parts and the writer of the image
          needed 8 more (`GenLow.pick1(::Rational{Int64})`, `GenLow.report()`,
          `GenMid.report1()`, `GenApp.julia_main()` and others).
        - Inference gives a function other code in another worktree:
          `GenApp.julia_main` has 57 edges in the first worktree and 60 in each
          other one (it inlines `println` there). The image of stock differs
          between worktrees too (188,582,768 and 188,583,416 bytes).
      - Decision point (the owner decides): the second pass is the price of
        equal bytes until S6 makes the parts before the image is written.
        1. A setting: the second pass runs only on request (for a release, and
           in the guard); the build of the edit cycle takes one pass (55 s), and
           its image differs from a whole build by what the run of the provider
           makes.
        2. Keep the two passes for each build until S6.
        3. Do S6 next, before the other items of S3.

        Asked 2026-11-23, with my recommendation (way 1). The owner gave no
        answer before the night and said to continue as planned: the question
        waits, each build keeps its two passes, and the work goes on with the
        other items of S3.
      - The guard has bounds for the sizes now (CompilerServer.jl `f36cf00`):
        each measure of `GEN_MEASURE_BOUNDS` is not above stock in the same
        step, or inside the bound of its gap: the package files (`.ji` 1.01,
        `.so` 1.13), the image of the executable (1.09), its folder (1.02), its
        build (3.7 for the first one, 1.7 for a later one), its build peak, its
        start, its peak, and the JIT compilations in use. 338 checks pass on the
        run of 2026-11-23.
      - Where the 14.8 MB of the image above stock are (the executable of the
        test project, 203,407,912 against 188,592,352 bytes; sections of the
        two files, and the logs of their objects):

        | what | bytes above stock | cause |
        |---|---|---|
        | `.symtab` and `.strtab` | 5.37 MB | 149,827 symbols against 65,614: 85,997 slots of parts (stock has 8,815 slots in all), and each part has its own symbols of the `ccall` slots |
        | the debug sections | 4.5 MB | a compile unit for each part: its own abbreviations, line program header, name tables |
        | the objects of the heap | 2.75 MB | what the run of the provider leaves: its module (0.90 MB: 222 methods, their bindings, code instances and types) and the code of Base for its types (1.85 MB: 2,467 method instances, 3,377 types, 1,448 entries of the dispatch cache, with inferred code) |
        | the tables after the objects of the heap | 1.6 MB | the slots and the functions of the parts in the tables of the image |
        | `.rela.dyn`, `.lrodata`, `.data.rel.ro`, `.eh_frame` | 2.4 MB | a relocation and a table entry for each slot and each function of a part |
        | `.text` | -1.9 MB | |

        A part has a slot of its own for each object that its code names, so
        the image has 9.8 times the slots of stock, each with a symbol, a
        relocation and a table entry: about 8 MB of the 14.8 MB follow from the
        slots.
      - The level of the debug information (`-g0` in the arguments of the
        image build; both images built again; the whole run of the executable,
        median of 7, is 558 to 565 ms for all four):

        | | image, level 1 | image, level 0 | a stack trace at level 0 |
        |---|---|---|---|
        | stock | 188,592,352 | 181,243,864 | function names, no file and no line |
        | parts | 203,407,912 | 191,666,896 | no frame of the image (built with the fault below) |

        Level 0 is no choice for a product that must show where an error is.
        `--trim` is not measured: `create_app` of PackageCompiler has no way
        for it, and the trim needs a build script of its own.
      - A fault found on the way: a stack trace in an executable with parts
        had no inlined frames and no method instances. The list of code of the
        writer of an image names a code instance more than once (50 thousand
        items for 32 thousand functions). The branch gives each item two
        indexes in the table of function pointers of the image, and only the
        last pair gets the code instance. The lookup of a frame takes the first
        index with the address of the function. So 23,197 of 24,577 function
        pointers found no code instance (stock: 0 of 12,631), and the table had
        99,937 indexes, 51,910 of them with no code instance. The package files
        do not have the fault.
        - A probe in the Julia tree (6 lines in `jl_create_native`, in code
          that the branch added; `docs/probes/one-table-index-for-each-code-instance.patch`
          of CompilerServer.jl): the table takes a code instance once. With it
          no pointer misses, the stack trace is that of stock, and the image is
          2.27 MB smaller (201,136,368 bytes). The 166 tests of CompilerServer.jl
          and the `compile_apart` tests of Julia pass.
        - The generated app now prints a stack trace of an error in compiled
          code (the line `trace` of `GenApp.julia_main()`), and the harness
          compares it with stock in the session of use and in the executable
          (`use_trace`, `exe_trace`). The guard has `exe_trace` as a known
          failure until the fix is in the branch (CompilerServer.jl `2f565bf`): on
          the committed Julia branch 362 checks pass, and the 4 executable steps
          report the known failure.
        - The harness with the probe (2026-11-23, executables with the
          comparison, 2, 4 and 8 agents): 365 checks pass. The image is
          201,193,792 bytes against 188,640,320 of stock (1.07; before 1.08),
          the start 76.0 ms against 79.6 ms, the stack trace is that of stock in
          the 4 executable steps and in the 23 sessions of use, and the image of
          each step differs from a whole build in 49 or 50 bytes.
        - The owner approved the fix on 2026-11-23: Julia branch
          `dd7c4b9ec4`. The guard has no known failure now, and the stack trace
          of the executable equals that of stock in each step (CompilerServer.jl
          `09a3f24`).
      - What the stack trace in the app showed next: the first stack trace of a
        process reads the debug information of the image, and the image with
        parts has a compile unit for each part. In the executable of the test
        project the first stack trace takes 35.9 ms and 34 MiB with stock, and
        49.4 ms and 69 MiB with parts (the second one 0.4 ms in both). So the
        peak of the executable, which now has a stack trace in it, is 283 MiB
        against 250 MiB (with no stack trace: 227 against 228). The guard has
        it as a gap with the bound 1.2.
      - A fault that the harness found on 2026-11-23, on the Julia branch
        with the two fixes (`ff99565fbb`): the image of the executable of the
        second worktree differed from a whole build in 112 bytes (the bound is
        64). 368 of 369 checks pass; this is the one that fails.
        - The 112 bytes: 50 as between two stock builds, and 62 in the numbers
          of the names of 30 adapter functions (`j_13_gfthunk` against
          `j_61_gfthunk`). The code is equal.
        - Cause: stock codegen names the adapters of a `@cfunction` with a
          counter of the process, and a part keeps them as local definitions.
          So the bytes of a part with a C callback depend on which parts the
          process made before it. The smallest example: one part, emitted two
          times in one process, gives two objects that differ in 1 byte.
        - Why it shows only now: the app records its session since S8, so the
          image has four functions that write to a terminal or a pipe, each
          with a C callback. The build of the second worktree listed them at
          another place: they are near text symbol 4,376 of the 48,444 of the
          image, by address, against 13,961 and 22,953 in the first worktree.
          A whole build there numbers their
          adapters in its own order; a rebuild takes the parts with the
          numbers of the process that made them. The fault is older than the
          two fixes: an edit that moves such a function in the list shows it
          too.
        - The same commit in a second worktree gives 0, 1 or 3 new parts, by
          the run (8 runs: 3, 0, 0, 0, 0, 1, 3, 0). With a new part the build
          takes two passes (about 115 s against about 62 s). The cause is the
          fact above
          that inference gives a function other code in another worktree; why
          it differs between runs is not known.
        - A probe in the Julia tree (10 changed lines in `emit_part_module`,
          in code that the branch added, and a test in `compile_apart`;
          `docs/probes/local-names-from-the-part.patch` of CompilerServer.jl):
          a definition that a part keeps for itself gets the name
          `jl_local#<index>`, by its place in the module of the part. With it:
          the two objects of the smallest example are equal; the image of the
          executable is 44,016 bytes smaller (201,686,216 against 201,730,232);
          the output and the stack trace of the executable are the same; a
          build of the package files with each part in the store takes the
          same time (3.48 s against 3.53 s, the median of 8 builds each, in
          turn); the 166 tests of CompilerServer.jl and the `compile_apart`
          tests pass.
        - A harness run with a first form of the probe (names that also hold
          the name of the part; the image was 0.46 MB larger): 366 of 369
          checks pass, and the image of each step differs from a whole build
          in 48 to 50 bytes. In that run the second worktree listed the code
          in the order of the first, so the run does not test the fix; the
          smallest example does. The 3 checks that fail are times, above their
          bounds by 0.1 to 4.5 %; the machine was busier, and the measure in
          turn shows no cost.
        - The owner approved the probe on 2026-11-23: Julia branch
          `d697d45a14`, with a test in `compile_apart`; change 24 of
          `docs/julia-changes.md` (CompilerServer.jl `9777558`).
        - The harness on that state: all 369 checks pass. The run had the case
          that failed before: the second worktree listed the four functions at
          another place again (text symbols 3,950 to 3,997 against 13,977 to
          23,025 in the first worktree) and made 4 new parts, and its image
          differs from a whole build in 49 bytes. The machine was busy in that
          run (load 16 to 20), so its times are no measure of the speed.
      - The bounds of the guard after the two fixes (CompilerServer.jl
        `09a3f24`): the image of the executable 1.07 (before 1.09), its first
        build 2.2 (before 3.7), a later build 1.6 (before 1.7).
      - Proposals for the size, each a change of how the branch emits a part
        (the owner decides; none is started):
        1. One slot for one object in an image, as stock has: the name of a
           slot comes from the key of its object, not from its part, and the
           link keeps one copy. It removes most of the 8 MB of the slots. It
           changes the objects of the store and the call of the emission.
        2. The debug information of the parts in a form that costs less: no
           name tables (about 1 MB of the file), and a table of the address
           ranges of the units, so that the first stack trace need not read
           each unit (the 35 MiB and 13 ms above; not tried).
        3. The image leaves out what the run of the provider made (2.75 MB):
           the changes of `docs/julia-changes.md` that were planned for equal
           bytes.
      - Left of S3: the decisions above, and the gate of the sizes with the
        bounds that they give.

- [ ] **S4. A first build that is not slower than stock.**
      - Measure where the time of the emission of all parts goes (the LLVM work
        of each object, the keys, the records, the round trips, the files).
      - Either make the emission as cheap as stock, or make the first build a
        stock build and the parts after it, on the free cores.
      - Decision point: I report both ways with their numbers, and the owner
        decides.
      - Gate: the first build with an empty store is not slower than stock.
      Facts found in the work (2026-11-23):
      - Where a build of the executable spends its time (test project, small,
        8 cores; the stages from the output of PackageCompiler, the timers of
        the provider and the image timings of Julia):

        | stage | stock | parts, each part in the store | parts, an empty store |
        |---|---|---|---|
        | before the image process | 2.7 s | 2.0 s | 2.0 s |
        | the image process until the machine code: its start, the load of the packages from their sources, the statements of the workload, inference | about 34 s | 34.1 s | about 34 s |
        | the machine code | 21.7 s: LLVM in 8 threads, 147.7 s of CPU time | 7.9 s: the provider checks 32,197 records | 167 s: the provider (emission 142.8 s, files of the store 8.9 s, checks 6.7 s, table 4.0 s, records 2.8 s) |
        | the heap of the image, the object files, the link | in the rest | 8.7 s | about 9 s |
        | all | 68.9 s | 53.9 s | about 212 s, then the second pass |

        A build with each part in the store runs on one core: 55 s of wall
        time, 54 s of CPU time.
      - Why the emission was slow. In the 146 s of the emission the main thread
        of the writer had 112 s of CPU time, and the worker threads 170 s
        together (1.2 cores; stock has 147.7 s for the same functions). A
        profile of the main thread: about 80 % of its time in
        `emit_part_module`, almost all of it for the map of the names of all
        code instances, which the branch made again for each part: 32 thousand
        parts with 50 thousand names each. The code generation had under 3 %
        of the samples.
      - A probe in the Julia tree (22 changed lines in code that the branch
        added; `docs/probes/one-names-map-for-each-emission-call.patch` of
        CompilerServer.jl): the map is made once for each call of
        `jl_emit_objects`. The whole build of the executable, with its two
        passes: 172.5 s (before: 258 s); the main thread has 31 s of CPU time in
        the emission.
      - With it, larger groups of parts for each call (CompilerServer.jl only;
        before: 4 parts for each thread). The whole build of the executable and
        the peak of a writer in the first build of the package files (stock:
        335 MiB, bound 1.15), by the parts for each thread in a group:

        | group | whole build of the executable | peak of a package writer |
        |---|---|---|
        | 4 | 172.5 s | 366 MiB |
        | 16 | 159.7 s | 367 MiB |
        | 32 | 149.5 s | 376 MiB |
        | 64 | 145.8 s | 387 MiB |

        The group is 32 now. The first build of the package files takes 4.9 s
        with each group (stock 3.7 s).
      - The harness with both probes of the Julia tree and groups of 64
        (2026-11-23): the first build of the executable 156.3 s (stock 76.0 s;
        before 266 to 272 s), after an edit 109.1 s (2 passes), with no new
        part 56.2 s, a whole build in the comparison 148 s (before 258 s), the
        image of each step 49 or 50 bytes from a whole build. 364 of 365 checks
        pass; the one that fails is the peak of the first build of the package
        files (394 MiB), which the group of 32 keeps at 376 MiB.
      - What is left of the first build against stock (about 70 s), each with
        its way:
        1. The second pass, 54 s: it goes when S6 makes the parts before the
           image is written, or with the setting of the open question of S3.
        2. The emission, about 44 s against 22 s: the code generation of the
           next parts while the worker threads compile (one pipeline in
           `jl_emit_objects` in place of groups) gives about 31 s.
        3. The first pass writes and links an image that the second pass
           writes again: about 9 s.
        4. The other way of this step, a first build by stock with the parts
           made after it: the executable is there after about 70 s, but it is
           not the executable of a rebuild in every byte; the parts cost one
           more build process of about 92 s on the free cores.
      - The owner approved the fix on 2026-11-23: Julia branch `ff99565fbb`.
      - The harness on that state (2026-11-23; test project, small, 8 cores,
        groups of 32 parts for each thread, wall time of the build of the
        executable):

        | step | stock | parts | passes |
        |---|---|---|---|
        | the first build | 78.4 s | 160.8 s | 2 |
        | after an edit of a leaf function | 72.2 s | 110.3 s | 2 |
        | the edit taken back | 71.3 s | 56.9 s | 1 |
        | a new worktree, the same commit | 77.5 s | 114.6 s | 2 |

        A whole build in the comparison takes 149 to 151 s. The first build is
        2.05 times stock (before the fix: 3.3 times).
      - Decision point (the owner decides): which of the ways 1 to 4 to take.

- [ ] **S5. Inference results from records.**
      - A writer takes the inference results of each function whose record
        holds, and infers only the others; the records check the identity of
        the code in depth, as the check of the parts does now. This also gives
        `install_apart` the check of the identity.
      - Decision point: the hook in Julia must be small and simple; if it is
        not, I stop and report.
      - Gate: the writers of an edit infer only the new parts; each output
        equals stock; the time of item 5 drops as S1 measures it.

      Facts found before the work (2026-11-23; nothing is built):
      - The hook is in stock Julia: `jl_set_typeinf_func(f)`, which is exported
        and which `Compiler.activate_codegen!()` uses. The runtime calls
        `f(mi, world, source_mode, trim_mode)` when it needs the code of a method
        instance, and takes the code instance that `f` answers. So a package can
        answer from the store first, and call the inference of Julia for the
        rest: no change of Julia for the hook.
      - The hook sees the requests of the runtime, not the inference of a
        callee inside the compiler. That fits: a function whose result comes
        from the store needs no inference of itself or of its callees.
      - What an answer from the store needs, each a question of design:
        1. The stored results of a method instance with no return type known:
           the name of a part holds the return type, so the store needs an
           index by method and types.
        2. The check of a record from records alone: the check of today
           (`apart_record_holds`) reads the code instances that inference made
           (their edges, and the identity of the code of the callees in depth).
        3. The code instance from the record, with the machine code of its
           part in the process (`jl_install_objects` of the branch), before the
           workload of a package runs.
        4. The inferred source, which later inference inlines: a record holds
           none, so a caller that is inferred new would get other code than in
           a whole build.
      - What it can save: of the 34 s that a build of the executable needs
        before its machine code, and of the 0.84 s of a writer of one package
        file, the part that is inference. That part is not measured alone yet.

- [ ] **S6. The reactive cycle.**
      - The compiler server of CompilerServer.jl keeps the worktree loaded,
        applies each edit, compiles only what the edit makes invalid, writes
        the new parts into the store, and runs the selected tests in the
        process that is already loaded.
      - The package files and the executable are made from the store after
        that, on the free cores, and S2 checks their bytes.
      - Gate: the cycle time of each edit is below stock; the products equal a
        whole build in every byte.

      Facts found before the work (2026-11-23; a measure only,
      `bench/reactive.jl` of CompilerServer.jl `fbfdbab`):
      - CompilerServer.jl has the loaded process already: `rc_load_tracked`
        loads the packages of a worktree from their sources, and
        `rc_apply_request` applies an edit (the ledger of the top-level
        expressions, and the replay of the items whose result an edit changes).
        The measure adds the store: after each apply the process runs the
        workload of the packages again and calls the provider of a writer with
        its own code instances, so the store gets the parts of its code. Then
        the writers of the package files build as in the harness.
      - It works from end to end on the test project: the 10 edits of
        `edits.jl` and their takings back are all applied.
      - A fault found on the way and repaired: the loaded process gave a
        package no origin, so `pkgdir` was nothing, each method had the absolute
        path of its file as its place, and no part of the store had a name of
        that process.
      - With no edit, the loaded process takes 1,606 of the 1,627 parts of the
        writers from the store: the two sides agree on the names and on the
        records. The loaded process has 4,039 more functions, which it compiled
        with the JIT and no package file has.
      - After an edit, the loaded process makes parts that the writers then
        take. The parts that the writers still make:

        | edit | the writers alone | after the loaded process |
        |---|---|---|
        | the body of a leaf function | 12 | 2 |
        | the body of a function that callers inline | 5 | 2 |
        | the bottom of a chain of inlined functions | 2 | 1 |
        | the type of a field of a struct | 7 | 3 |
        | lines that move | 168 | 168 |
        | a file with a new name | 168 | 168 |

      - What the cycle costs in the loaded process today, for an edit of a
        body: the apply about 8 s, the workload 0.4 s, the parts about 2 s.
        The writers after it take 2.6 to 2.8 s, as with no loaded process. So
        it is no gain yet. The causes:
        1. The apply: 0.2 s for a comment, 3.5 s for lines that move, about 8 s
           for a body. The checks of the replay start two processes that load
           the program of before the edit from its sources (4.5 s and 3.9 s in
           one measured apply).
        2. The parts: after an edit of a body the loaded process makes about
           630 parts, 576 of them with names that no build had before (the
           apply evaluates about 25 expressions again, and the code of them and
           of their callers gets new names).
        3. Lines that move, and a file with a new name: the methods of the
           loaded process keep their old places, and the place of a method is
           in the name of its part.
        4. The list of functions: the loaded process has what its session
           compiled, the writer has what the workload of its package compiled.
      - Design questions for the owner, before the work of this step: how the
        replay gets the program of before the edit with no new load; which
        list of functions the loaded process compiles; how a method keeps its
        place when its lines move; who writes the package files and the image
        after the loaded process (a writer process of today takes 0.84 s for a
        package and 54 s for the executable with each part in the store).

      Facts of 2026-11-23, noon, after the owner made this step the next one
      (`bench/reactive.jl` with the memory of the process; the machine was
      busy, load 13 to 23, so each time is an upper bound):
      - The loaded process: the load of the 3 packages from source 5.45 s, the
        first workload 1.2 s, resident memory 725 MiB after the load and
        1,069 MiB after 20 applies (about 17 MiB for each apply).
      - The apply of an edit of a body takes 11.6 s there (about 8 s on a
        quiet machine), but its own work is 0.40 s: "applied 25 expressions
        and 0 removals in 401.2 ms". The rest is the two check processes,
        each of which loads the project again.
      - The 25 expressions: the edited method, and 24 expressions of
        `src/part2.jl` of the three packages whose result the trial found
        changed (8 for each package). They are right to evaluate again.
      - The 576 parts with new names after an edit of a body (192 for each
        package whose expressions the apply evaluates again): each of the 24
        expressions has an anonymous function at the top level, and Julia
        names it with a counter of the module (`GenLow.var"#159#160"`). The
        new evaluation gives it the next numbers, so the function and the
        code of Base for it (`iterate`, `collect_to_with_first!`, `grow_to!`,
        8 functions for each) have types that no build has. A writer process
        gives them the numbers of a load from the start. So these parts serve
        no build: about 2 s of the cycle is lost on them. The parts of really
        changed code are about 60 (the writers alone make 21).
      - The apply already knows what it made invalid: 172 method instances of
        methods that it defined again ("cone replaced") and 145 whose code
        the edit closed ("cone closed"). The measure does not use that list:
        it gives the provider all 7,168 functions of the process, and the
        provider checks each record again (1.44 s with nothing to do).
      - The start of a binary by its shape (time to the first line, median of
        7 starts, the same busy machine): Julia with the base image 104.5 ms;
        the base image and the 3 package files of the project 132.7 ms; the
        first line of the app from them 133.9 ms. The executable with one
        image for all: 78.2 ms (stock), 80.2 ms (parts), on a quiet machine.
      - What follows for the work, with no decision needed: the loaded process
        gives the store only the parts of the code that the apply made
        invalid, and keeps the result of each record check for a code
        instance that stays valid.
      - Decision points (the owner decides): the shape of the binary in the
        cycle of seconds (asked 2026-11-23); how the check of an apply gets
        the program of before the edit with no new load; names of anonymous
        functions of the top level that do not come from a counter.
      - The provider with only the new code (CompilerServer.jl `79fe1ab`,
        `bench/reactive.jl`; CPU time of the loaded process, because the
        machine ran other jobs): a function with a new code instance since
        the last call goes to the provider, the others not. With no edit:
        0.08 s (all 7,168 functions: 2.7 to 3.2 s). After an edit of a body:
        827 functions, 672 new parts, median 6.3 s (all functions: 6.6 to
        10.0 s, and that list grows with each apply, from 7,732 to 10,342 in
        6 applies). The cost is the new parts: 576 of code with counter names
        and about 110 of functions that call such code, which are made again
        at each edit. Without the 576 (a filter by the form of the name, for
        the measure): 203 functions, 120 new parts, median 2.5 s. The code
        that the edit really changed is about 60 parts. So the names from a
        counter are the next blocker of this stage.
      - The owner, 2026-11-23, about the question of the shape: "I need more
        documentation, especially diagrams, to understand the whole build
        process. [...] I can't decide becuase I don't understand what's going
        on." The answer is `docs/architecture.md` of CompilerServer.jl
        (`6197728`), with nine diagrams: the stages of a build, what depends
        on what, the files, stock Julia, the merged branch and
        CompilerServer.jl side by side, four case studies, and the three
        decisions with their options. The question of the shape waits until
        the owner read it.
      - The owner read it, 2026-11-23: "decision 1: all shapes should be
        possible like in merged branch, no? decision 2: I don't understand why
        would a forked child write the parents memory? copy-on-write?
        decision 3: fix the counter issue".
        - Decision 1 (the owner): each shape of the binary must be possible.
          The shapes are writers behind one front (the loaded process that
          applies the edit and makes the parts of the cone); only the order of
          the writers is open.
        - Decision 2: the owner is right that a fork is copy-on-write. The one
          exception is the JIT: on Linux it writes new code through a handle
          of `/proc/self/mem` that it opened at its start, and after a fork
          that handle still names the memory of the parent. Measured
          (`test/gates/fork_compile.jl` of CompilerServer.jl, 40 forks, parent
          and child each compile 30 new functions, one Julia thread, one GC
          thread): a plain fork fails (children: illegal instruction; the
          parent: segmentation fault); when the child first opens its own
          `/proc/self/mem` and puts it on the same handle number (`open`,
          `dup3`, `close` from Julia code), 0 of 40 children fail and all
          1,200 functions of the parent are right. So the checks of an apply
          can run in a fork with no change of Julia. Asked 2026-11-23: do I
          use it. The owner: "yes".
          Done (CompilerServer.jl `42e980e`): `rc_in_copy` of `src/replay.jl`
          forks where the process can fork (Linux, one Julia thread, a JIT
          that writes through `/proc/self/mem`), and else starts a new process
          as before. The child repairs the handle first, collects no garbage,
          answers through a pipe and leaves through `_exit`. 167 tests pass
          (one new: an apply whose checks fork, in a process that compiles new
          code after the forks). The gate of the edit cases passes with
          `--threads=1`: 43 applied, 12 refused, each as expected, and the
          program equals a fresh load. Measured on a busy machine (load 26 to
          29), the edit of a body: an apply takes 3.0 to 4.0 s (before, on the
          same machine: 11 to 19 s; about 8 s on a quiet one). Of that: the
          trial 2.1 s, the check of the load order 0.3 s, the evaluation of
          the changed expressions 0.3 s.
          What is left: the trial evaluates each expression whose result can
          depend on an edit (97 here) and compares the results. It does not
          know which of them the edit can reach, so its time grows with the
          project. A record of what each such expression ran, taken at the
          load, can limit the trial to the expressions that the edit reaches;
          not designed.
        - Decision 3 (the owner): fix the names from a counter.
          The cause is wider than the counter (`test/gates/closure_names.jl`
          of CompilerServer.jl `4df9d06`). Julia names a closure by the history
          of the process, with two rules: at the top level a counter of the
          module (`jl_module_next_counter`), and inside a function `f` the
          first name `f##0`, `f##1`, ... that the module does not have
          (`julia-module-unique-name` in `src/ast.c`). The definition
          `f(v) = map(x -> x + 1, v)`, evaluated three times in one process,
          gives `#f##0#f##1`, `#f##2#f##3` and `#f##4#f##5`. So each edit of a
          function with a closure gives, in the loaded process, a name that no
          writer process has. The ways (section 11.5 of
          `docs/architecture.md`): the loaded process gives an expression the
          names of its first evaluation (needs a way to set the counter and to
          free the old names: two small Julia changes); names from the place
          of the definition (a change of the lowering); or the loaded process
          writes the products itself in a fork, so that no name must agree in
          the cycle of the person. Not chosen yet.

      The image of the executable from a fork of the loaded process
      (2026-11-23; the owner approved the experiment: "Yes"; CompilerServer.jl
      `f79b8fa`, `bench/fork_image.jl`):
      - The way: the loaded process runs in the output mode of the image
        process of PackageCompiler (`--output-o`, `--pkgimages=no`, one Julia
        thread, one thread of the collector, the prelude of the provider). For
        a save it forks. The fork repairs the handle of the JIT, does the end
        of the script of the image process, points the image writer at a new
        archive (it writes the field `outputo` of `jl_options`) and calls
        `jl_write_compiler_output`, which Julia exports. The archive links as
        PackageCompiler links its own. No change of Julia.
      - It works: the executable with the image of a save gives the output of
        its sources, with no edit and after the edit of the body of a leaf
        function; it compiles 1 function when it runs.
      - A fault of the provider, found and repaired on the way: a process that
        defined a method again holds the method that dispatch finds and the one
        that it replaced; Julia keeps the code instances of both, and both have
        one part name (the same place and types). The provider gave both the
        machine code of the first in the list, so a dynamic call of the edited
        function ran the old code (4 of the 5 numbers of the output were new,
        the picture was old). Now a name stands for the code instances of the
        method that dispatch finds (`apart_dispatch_finds`), and the writer
        compiles the function of the replaced method itself. 172 tests pass.
      - The cost (busy machine, load 5 to 13): a save 59.5 to 68.6 s, of which
        50.6 to 59.2 s until the provider ends and 8.9 to 9.4 s for the heap
        and the objects; the link 3.8 s; the apply 3.0 s. So about 67 s from
        the edit to the executable (the writer way: 56.9 s with no new part,
        110.3 s with one). The image has 229 to 232 MB against 201.7 MB: it
        holds CompilerServer.jl and the measure script too. The job peaks at
        6.1 GiB.
      - Why the 50 to 59 s: the image writer of Julia infers the code of each
        selected function before it calls the provider, and the provider
        checks the record of each of the 36,700 functions. Both are work for
        code that did not change, and the fork does it again at each save.
      - What does not help: an inference of all code in the loaded process
        before the save. Julia does not keep the result between two calls
        (99,166 functions: 28.8 s, then 27.6 s again; 1.1 GB more memory for
        each call).
      - What helps, by the measure: the provider answers before inference,
        from a table that the loaded process keeps (a code instance that is
        still valid has its checked part). Then the fork infers and checks
        only new code, and about 13 s are left (heap, objects, link): the
        floor of one image for all. This is the form of the hook that the
        review of 2026-11-22 proposed ("the provider answers the list to
        compile with the table", `docs/julia-changes.md`), and it is a change
        of the Julia branch.
      - Also open for this way: the image keeps the replaced methods and the
        code that the loaded process itself needs (CompilerServer.jl); the
        merged branch prunes them in its image writer.
      - Decision point (the owner decides): the change of the hook in the
        Julia branch, after a probe. The owner, 2026-11-23: "yes" to the
        probe.

      The probe (2026-11-23; CompilerServer.jl `d421d09`,
      `bench/fork_image.jl`): the loaded process prepares the answers of the
      image build.
      - It needs NO change of Julia. Stock Julia exports
        `jl_set_compile_and_emit_func`: a process can put its own function in
        place of the driver of an image build
        (`Compiler.compile_and_emit_native`, which selects the code and infers
        each function of it). The writer calls the driver in the world of the
        compiler, where a new method does not exist, so the function is an
        opaque closure, which runs in the world that made it. The provider
        stays our hook (`jl_set_code_parts`).
      - The way: the loaded process calls the stock driver and then the
        provider itself (`prepare!`), and keeps the two answers: `svec(code,
        code instances)`, with no source for a function that the table
        serves, and the table. Its driver and its provider answer them in the
        fork. A fork has the memory of its parent, so the answers hold in it
        as they are: the same code instances, the same objects of the slots.
        The fork takes each answer out of its global before the image is
        saved.
      - Measured (test project, small, 8 cores, a quiet machine; the edit of
        the body of a leaf function):

        | step | time |
        |---|---|
        | a save where the fork does the whole work | 62.0 s (53.8 s before the write) |
        | prepare in the loaded process, no edit | 40.2 s (driver) + 8.8 s (provider: 36,335 taken, 126 new) |
        | a save with prepared answers, no edit | 9.96 s |
        | apply of the edit | 3.1 s |
        | prepare in the loaded process, after the edit | 41.6 s + 164.2 s (1,798 new parts) |
        | a save with prepared answers, after the edit | 13.1 s |
        | the link of an archive | 3.6 to 3.8 s |

        The executable gives the output of its sources with each image and
        compiles 1 function when it runs. The peak of the job is 14.0 GiB (the
        prepare step holds the code of all functions for a time). The images
        have 246 to 253 MB (the normal build: 201.7 MB): the inference in the
        loaded process leaves code instances in the caches of the methods.
      - What it shows: with the answers ready, a save is the heap, the objects
        and the link: 10 to 13 s and 4 s. That is the floor of one image for
        all, and it is 4 to 8 times less than the writer way (56.9 to
        110.3 s).
      - What is not built: the prepare step does the whole work in the loaded
        process. It must become incremental: after an apply, infer only the
        functions with new code, give the provider only those, change the
        kept table for them, and keep the order of the code instances of a
        whole build. The stock driver has no entry for a part of the list;
        its inner steps are functions of `Base.Compiler`
        (`collect_all_method_defs`, `enqueue_specializations!`,
        `typeinf_ext_toplevel` with a list).
      - Two faults in the names of the parts, found and repaired: the same
        function had three names (in the normal build of the executable, in
        the fork, in the loaded process), so no part of one served the others.
        1. The package kept the hash of its settings in a global. The workload
           that runs when the package compiles filled it, and the package
           file saved it. A process that loaded the package took the hash of
           the compile process (with `--pkgimages=no`: of a process with
           optimization level 0). The workload now leaves no global of its
           process.
        2. The settings took the name of the processor from `Sys.CPU_NAME`,
           which a process that writes an image empties before it calls the
           provider (`Sys.__uninit_build`). Each normal build of an image had
           the name "". The settings now ask the runtime (`jl_get_cpu_name`).
        After the repair, the first save of the loaded process takes 32,600 of
        its 36,346 parts from the store of the normal build (before: none).
        Each part name changes with this commit. 175 tests pass.
      - The harness after the repair of the names (2026-11-23) failed: 16 of
        369 checks, of which 11 are one fault: the executable with parts did
        not load (`undefined symbol: japart_e509374c7db46d08.2`). With one
        name for a function in each kind of process, the writer of the image
        took 1,842 parts that the package writers of the same store made.
        Before, a package build and an image build never shared a part, by
        the accident of the two faults above.
        - The fault that it showed, and that is OPEN: a part that a package
          writer makes can call a function under a name with a suffix (`.2`).
          The package writer resolves that name by an alias. No object of a
          system image defines it.
        - The rule until it is repaired (CompilerServer.jl, the commit after
          `d421d09`): the kind of product is one of the settings of a part
          name (`apart_for_image!`: a system image, or a package file and a
          running process). The provider sets it from its `system_image`
          argument. The order of the harness (the package files, then the
          executable, with one store) gives a correct executable again, with
          32,640 new parts as before. 177 tests pass.
        - What the rule costs: a function of a package has two parts in a
          store, one for each kind of product, as before the repair.
        - The other 5 checks that failed are times, on a machine that ran
          other jobs in that half hour (the stock builds of the executable
          took 87 s, not 78 s).
        - The harness with the rule (CompilerServer.jl `3367bf0`, a quiet
          machine): all 369 checks pass. The executable by the writer way:
          the first build 162.3 s, after an edit 112.4 s, with no new part
          57.6 s, a new worktree 64.5 s; each image is 47 to 50 bytes from a
          whole build.
      - Decision point (the owner decides): build the incremental prepare
        step. No Julia change is in it, so far.
        The owner, 2026-11-23: "Yes".

      The incremental prepare step (the owner approved it on 2026-11-23). Its
      parts, fixed here:
      - [x] F1. The provider keeps what it served: a session
            (`ApartSession` of `src/provider.jl`) holds the part of each code
            instance that its last call served. A call with a session reads
            and checks a record only for a code instance that the session does
            not have under the same name. A writer process has no session, so
            its work does not change. 177 tests pass.
      - [x] F2. The loaded process does the work of the driver only for new
            code (`bench/fork_image.jl`: `image_selection`, `driver_update`,
            `method_cache_list`, `prepare!`): the selection as the stock
            driver does it (functions of `Base.Compiler`), then the compile
            pass with each code instance that stays marked as done in its
            queue, so that inference runs only for a function with no valid
            code instance of the last prepare, and the walk of the callees
            stops at code that stays. A pair stays when its code instance is
            valid and it has its source, or its part of the session under the
            name of now. A function whose part stops to serve (a function that
            it calls is gone) gets its source again (`restore_sources!`): the
            writer then compiles it itself, and without that the fork crashed
            in the code generator. The list of the code instances of the
            method caches is made again from the whole list (0.07 s).
      - [x] F3. The measure (CompilerServer.jl, the commit of 2026-11-23 with
            F1 to F3; test project, small, 8 cores, a quiet machine; the edit
            of the bottom of a chain of inlined functions):

            | step | time |
            |---|---|
            | load of the project in the loaded process | 3.2 s, once |
            | the first prepare: the whole work | 38.8 s (driver) + 8.6 s (provider), once |
            | apply of the edit | 2.6 s |
            | workload and statements again | 1.3 s |
            | prepare after the edit | 1.7 s: driver 0.65 s, list 0.06 s, provider 0.95 s |
            | save in a fork | 10.2 s |
            | link | 3.8 s |
            | from the edit to the executable | 19.6 s |

            The writer way takes 57.6 s with no new part and 112.4 s with a
            new part; stock takes 73 to 80 s. The executable gives the output
            of its sources. A prepare with no change takes 1.6 s. With an edit
            whose parts the store did not have ("a new function": 6 new
            parts): prepare 2.0 s, save 11.1 s.
            - A fault found on the way, in each kind of build: the manifest of
              a product was made with `Tuple{String, String}[parts...]`, a
              call with one argument for each part (36,584 here). Julia
              compiles a version of that call for each count of arguments.
              When the loaded process made the part of that version, LLVM
              took 133 s for it (the SLP vectorizer, 95 % of the samples of a
              profile). The same form was at four more places of the provider
              and of the emission; each is a `collect` now.
            - The fork empties the kept pairs, the session and the caches of
              the package before the image is saved: the image is 247 MB
              (before: up to 334 MB; the normal build: 201.7 MB).
            - What the time is now: the save (the heap and the objects of one
              image for all) and the link are 14 of the 19.6 s. The apply is
              2.6 s, of which the trial is about 2 s.
      - [x] F4. The mechanism is in the package (CompilerServer.jl `5981b48`):
            `src/image.jl` with `ImageWriter`, `image_prepare!` and
            `image_save`; the repair of the handle of the JIT is one function
            for the checks of an apply and for the save
            (`rc_own_jit_memory!`). `bench/fork_image.jl` is the measure with
            these functions, and needs no prelude of a store.
            `test/gates/fork_image.jl` is the gate: the normal build, the
            loaded process with a save with no edit and a save after an edit,
            the link of each archive, and the output of the executable with
            each image against the reference of its sources. It passes on a
            new store with the edit of the type of a field of a struct: the
            first prepare 51.8 s, a save 9.2 s; then the apply 3.2 s, the
            workload 0.7 s, the prepare 3.7 s, the save 9.7 s, the link 3.8 s:
            21.0 s from the edit to the executable. 177 tests pass, and the
            harness passes all 369 checks with the provider of F1.
      Not in these parts: the order of the list as a whole build gives it
      (the image of a fork is not compared byte for byte with a whole build),
      the code that the loaded process itself needs and the replaced methods
      in the image, and the names of closures.
      What is open after these parts, for the fork way:
      - The save and the link are 14 of the 20 s: one image of 200 MB for
        each edit. Under that floor are only a file of the changes that the
        binary installs when it starts, and the package files.
      - The image of a fork is 247 MB against 201 MB of the normal build: it
        holds CompilerServer.jl, the code that the loaded process compiled
        for its own work, and the methods that an edit replaced.
      - The image of a fork is not compared byte for byte with a whole build.
      - The apply is 2.6 to 3.2 s, of which the trial is about 2 s; the trial
        does not know which expressions an edit can reach.
      - The first prepare of a loaded process does the whole work once (about
        50 s here); a loaded process that starts from an image, as the server
        of the merged branch does, would not need it.
      - The loaded process is one process of the measure script; the server
        of the package (`src/server.jl`) does not have the image writer yet.

      The file of changes (the owner, 2026-11-23, to the question "Do I build
      that shape next?": "Yes"). The binary keeps the image of the first
      build, and it loads a small file with the changed code when it starts.
      An edit then writes some hundred kilobytes, not one image of 200 MB.
      Its parts, fixed here:
      - [x] C1. The probe at small size (`docs/probes/changes` of
            CompilerServer.jl `261eeaa`: a package of 5 functions, `kinds.sh`): what a
            package file of stock Julia can carry of the changes of a process.
            The facts:
            - A normal Julia process that has the program from images can
              write a package file: it sets the options of a package build
              (`incremental`, `outputo`, `outputji` of `jl_options`) and
              exits. No output mode from the start, no new Julia function.
            - The module of the changes (`Changes`) must be the module of the
              build: the process makes it in `Base.__toplevel__` while the
              options of a package build are set, before the first edit. Then
              each new root of a method gets the key of that module. Without
              it the load crashed in `jl_copy_roots`.
            - The code: the process gives its new code instances with the
              stock list (`jl_set_newly_inferred`, `jl_push_newly_inferred`
              with `jl_tag_newly_inferred_enable`). The stock driver compiles
              them, and the file keeps them. The list must be a global: the
              runtime does not keep it alive (a crash in `queue_used` with a
              temporary list).
            - The methods need a change of Julia. The writer lists a method
              for the load only when no image holds its module. A new method
              of a module of an image is saved as an object, and the load
              does not make it active: the program gave the old result. An
              insert by hand after the load fails the check by one world. The
              probe patch (`session-methods.patch`, 25 lines in
              `src/staticdata_utils.c`): `jl_set_session_methods(list)`, the
              methods that a process asks its package file to carry. A first
              form, "each method that no image holds", also took the helper
              functions of the tool; so the form is a list.
            - The load is stock: `jl_restore_package_image_from_file`, then
              the check `Base.ReinferUtils.insert_backedges_typeinf`.
            - The names. Stock Julia does not carry a new or changed name of
              a module of an image (a closure type, a new function, a
              constant, a struct that is defined again). Without the names, a
              specialization that the program compiles at its run fails with
              `UndefVarError`, and a changed struct gives the old result with
              no error. In package code, with no Julia change: the values of
              the names travel as data of the module of the changes; the
              loader installs each with the stock `jl_replace_binding`, which
              makes the code that read the old meaning invalid. Then it gives
              the new partition the world of the images
              (`jl_require_world`), and it removes the mark
              (`did_scan_source & 0x4`) that these replaces put on the
              methods of the module; else the check refuses the code of the
              file. These are two writes into internals of Julia.
            - The limit of that way: a package file that the program loads
              after the file of changes is checked as if the new names were
              in the first image. The clean form is a rule in the check of
              Julia: a partition that an image brought is not a change for
              the code of that image. Not written.
            - Result: an edit of a body, a closure, a new function, a
              constant and a struct that is defined again: each code instance
              of the file is valid at the load, the result is that of the
              edit, and no function of the package compiles again.
      - [x] C2. The probe at the size of the test project
            (`docs/probes/changes/scale.jl`; small project, 8 cores, load
            average 4): the executable of the normal build (169.7 s, image
            201.4 MB), then one process that starts from that image, evaluates
            the changed expression, compiles again, and writes the file at
            its exit; then the program with the image and the file.

            | edit | compiled again | the whole process, from its start to its exit | the file (`Changes.so`) |
            |---|---|---|---|
            | the body of a leaf function | 53 specializations, 0.29 s | 1.46 s | 128 KB |
            | the body of a function that callers inline | 14, 0.06 s | 0.92 s | 102 KB |
            | the bottom of a chain of inlined functions | 11, 0.17 s | 1.12 s | 113 KB |
            | a new function | 0 | 0.81 s | 73 KB, 2 names |
            | a new method of a function of the package below | 0 | 0.81 s | 73 KB |
            | the value of a constant | 9, 0.06 s | 1.04 s | 98 KB, 1 name |

            - In that time: the start of the process from the image 0.27 s,
              the evaluation of the changed expression 0.4 to 9 ms, the write
              at the exit about 0.5 s. The link of the file takes 0.012 s.
            - The program with the first image and the file gives the output
              of a session from the edited sources, for each edit. The load
              of the file: restore 0.6 to 1.5 ms, check 0.5 to 0.9 ms. The
              program compiles no function of the project when it runs.
            - What compiles again needs no run of the workload: each
              specialization whose machine code of the image is invalid now,
              or whose method the edit replaced, by its signature (so the
              method that dispatch finds now gets it).
            - The probe takes each new code instance of its process, also
              those of its own script (147 with no invalid code). The
              mechanism takes only the code of the program, so its files are
              smaller.
            - Not in the probe: the cone of a changed type at this size (the
              apply of the server makes it), a method that an edit deletes,
              `using`, `import` and `export`, a second edit after the first
              one, a write by a fork, and the load at the start of the
              executable itself (the probe runs the entry of the application
              in a Julia process with the image).
      - [x] C3. Decision point (the owner decides): commit the change
            `jl_set_session_methods` to the Julia branch. The owner,
            2026-11-23: "Yes". It is Julia `27c6d4974d` (change 25 of the
            list), with a test in `test/compile_apart.jl`: a process adds a
            method to `Base.sum` and writes it; a new process restores the
            file, with the list (the call gives the new result) and without
            it (no method matches).
      - [x] C4. The mechanism in the package (`src/changes.jl`, CompilerServer.jl `13bd47e`):
            `changes_begin!` (the session), `changes_stale` and
            `changes_compile_again!`, `changes_select`, `changes_write!`,
            `changes_link`, `changes_put`, `changes_load` with
            `changes_install!`. The process of the changes is a new process
            for each build that starts from the first image
            (`changes_build`). The facts and the decisions:
            - The first image is the image of a loaded process (the fork
              way): only that image holds CompilerServer.jl, which the
              process of the changes needs for the apply and the program
              needs for the load. An image of the normal build does not
              serve.
            - One file with all changes since the first image, and no chain
              of files: the process starts from the first image and applies
              the sources of now against the copy of the sources of the
              image, so each file is whole by itself. The case with two
              edits of the gate shows it.
            - The process starts from the image by another path (a link to
              the image), so it finds no file of changes beside its image.
            - A fault found: the image kept the build driver that the first
              loaded process had put in place (the driver of Julia is a root
              of an image), and its machine code was in the memory of that
              process only. The process of the changes crashed in its write.
              Now the fork that writes an image puts the stock driver back
              (`src/image.jl`).
            - A fault found: the stock check looks up the callees of a code
              instance in the first world of that code instance, which the
              restore sets to the world in which the methods of the file get
              active. A method that the install deletes after that was still
              active in that world, and the check refused the callers. Now
              the loader gives the code of the file the world after the
              install (a write of the field `min_world`).
            - A build does not compile again what was invalid in the image
              before the edit (94 specializations of the first image here):
              the session takes that list at its start.
            - A file belongs to one image: `changes_base!` gives the image
              a token, each file names the token of its image
              (`Changes.id`), and the program refuses a file of another image
              before it restores it. The module ids of two images can be
              equal (with fixed object ids they come from the names), and a
              file of another image names objects by their place in an image
              that is not there.
            - The functions of the load and of the build are compiled in the
              loaded process of the first build (`changes_warm`), and not in
              the package file. With compile statements in the package file,
              that file had 13.2 MB and not 6.5 MB, and each process that
              loads the package took 20 ms and 13 MB more (measured in turn,
              6 times each). The guard of the harness showed it.
      - [x] C5. The start of the executable loads the file when it is beside
            the image, in the folder `<image>.changes`: the start function
            (`__init__`) of CompilerServer.jl, which the image of a loaded
            process holds. A run of the executable takes 5 to 20 ms more with
            a file (0.57 to 0.64 s against 0.565 s).
      - [x] C6. The join with the apply of the server: the apply runs in the
            process of the changes itself, because that process starts from
            an image with the package. What it carries, by the ids of the
            change catalog: methods (A), types with their cone (B),
            constants (C1), an include (C4), macros (D1), moved lines (H1)
            and a file with a new name (H3). The apply records each move of
            a method of the image and each removal of a name for the file
            (`changes_record_move!`, `changes_record_removal!`); the load
            does them again. A method that the apply deleted is found by a
            look at the method table, and the load deletes it again.
            - Each other change gives the status `:whole` with its reason (a
              global variable, `using`, `import`, `export`, a new module, a
              docstring of a module, a statement with a state; a refusal of
              the apply; a changed project file). NOT built: the command
              that then writes the whole image by itself.
      - [x] C7. The gate `test/gates/changes.jl`: the first build, then each
            of the 10 edits of `bench/edits.jl` and one case with two edits.
            For each one the executable with the first image and the file
            gives the output of a session from the edited sources, and it
            compiles no function of the project; its stack trace is that
            of the edited sources too, also after an edit that moves lines.
            The measure (small test project, 8 cores; jobs of another session
            ran on other cores):

            | edit | from the start of the process to the linked file | of that: the apply | compile again | the file |
            |---|---|---|---|---|
            | a comment | 1.1 s (nothing changed: no file) | 0.6 s |  |  |
            | lines that move | 0.6 s | 0.3 s | 0 | 10 KB |
            | a new method of a function of the package below | 2.0 s | 1.2 s | 0.2 s | 140 KB |
            | a file with a new name | 2.7 s | 1.5 s | 0.5 s | 216 KB |
            | a new function | 3.0 s | 1.9 s | 0.4 s | 218 KB |
            | the value of a constant | 3.1 s | 1.9 s | 0.4 s | 223 KB |
            | the bottom of a chain of inlined functions | 3.9 s | 2.6 s | 0.6 s | 294 KB |
            | the body of a function that callers inline | 4.1 s | 2.7 s | 0.6 s | 293 KB |
            | the type of a field of a struct | 4.3 s | 2.9 s | 0.6 s | 315 KB |
            | the body of a leaf function | 5.4 s | 3.2 s | 1.3 s | 304 KB |
            | two edits together | 3.4 s | 2.1 s | 0.5 s | 304 KB |

            The whole image for such an edit takes 19.6 to 21.0 s. The first
            build: the normal build 161 s, then the loaded process 69 s and
            the link 4 s. The tests of the package: 186 pass, with a test of
            7 kinds of edit of a small package (`test/packages/ChangesApp`).
            The gate of the image from a fork passes.
            The gate of the 55 edit cases of the apply passes. The documents
            are current (`docs/architecture.md` with a diagram,
            `docs/julia-changes.md`).
            - NOT done: a scenario of the harness (`bench/run.jl`) for the
              file of changes.
      The apply, cheaper (the owner, 2026-11-24, to the question "Do I make
      the apply cheaper next?": "Good, continue"). Its parts (CompilerServer.jl
      `e6e6c5d`):
      - [x] D1. The measure. A trace of the compiles of one build of the
            process of the changes (the edit of the body of a leaf function,
            4.4 s): 614 functions, 2.36 s. Of that: 1.17 s for 240 closures
            of top-level statements of the project, which each evaluation of
            a candidate of the trial makes again with new names; 0.52 s for
            94 specializations with stale code of the image (the work that
            must be done); 0.29 s for code of Base, of which 0.19 s was the
            print of the result; 0.21 s for other code of the project (the
            generated functions that the apply evaluated again); 0.17 s for
            66 functions of CompilerServer.jl that the image does not hold.
      - [x] D2. A generated function is evaluated again only when its
            generator gives another body. Before, each generated function at
            or after the first change in the load order was a change of each
            edit (8, 16 or 24 of the 24 here), because its generator can run
            code that the edit changed.
            - Julia runs the generator of a method in the world in which the
              method was defined. So the method itself always gives the body
              of then, and a first form of the rule that asked the method
              (`get_staged`) saw no difference: the new test showed it. The
              trial runs the generator function itself in the world of now
              (`rc_staged_print`), for each specialization that the method
              has, and prints the expression that it answers.
            - The pass is at the end of the trial, in the program of after
              all changes, for each generated function of the ledger: a
              generator runs at a call, so its body has no place in the load
              order. (The rule before did not look at a generated function
              before the first change in the load order.)
            - A generator that gives a new body at each run is a change each
              time, as before.
            - The test: `test/packages/GenDepApp` (an edit of a function that
              a generator runs evaluates that generated function again, and
              not the other one; an edit of another function evaluates none).
      - [x] D3. The copy of the process that does the trial or a check runs
            code that has no machine code in the interpreter (`rc_in_fork`
            sets `compile_enabled` of `jl_options` to 3). It evaluates only
            to compare, and it ends after its answer. The trial: 0.5 to 1.1 s
            (before: 2.3 to 2.4 s).
            - A fault found: with the interpreter, the check of the items
              that the apply evaluates again refused the edit of the type of
              a field. A method that a process defines while it interprets
              keeps its code as one object, and each read answers that
              object; a method of an image keeps it packed, and each read
              unpacks a copy. The print of the methods reads the code of a
              method two times in one walk, and it prints an object that it
              saw before as seen. Now it reads a copy each time
              (`rc_method_code`).
      - [x] D4. The entry of the process (`changes_main`) prints its result
            with plain values and is compiled in the first build; the fork
            function does not compile again for each closure that it gets
            (`@nospecialize`). The measure, by the gate (the second pass over
            the edits on one first image; small test project, 8 cores, load
            average 4):

            | edit | from the start of the process to the linked file | of that: the apply | compile again | the file |
            |---|---|---|---|---|
            | a comment | 0.35 s (nothing changed: no file) | 0.17 s | | |
            | lines that move | 0.55 s | 0.26 s | 0.04 s | 10 KB |
            | a new method of a function of the package below | 0.75 s | 0.46 s | 0.04 s | 10 KB |
            | a new function | 0.90 s | 0.61 s | 0.04 s | 10 KB |
            | a file with a new name | 0.90 s | 0.62 s | 0.03 s | 10 KB |
            | the value of a constant | 1.18 s | 0.77 s | 0.07 s | 48 KB |
            | the body of a function that callers inline | 1.25 s | 0.82 s | 0.08 s | 53 KB |
            | the bottom of a chain of inlined functions | 1.33 s | 0.83 s | 0.09 s | 64 KB |
            | the body of a leaf function | 1.53 s | 0.92 s | 0.13 s | 79 KB |
            | the type of a field of a struct | 1.78 s | 1.10 s | 0.12 s | 95 KB |
            | two edits together | 1.55 s | 0.94 s | 0.12 s | 79 KB |

            Before these parts: 0.6 to 5.4 s, and files of 10 to 315 KB. One
            build now compiles 140 functions in 0.33 s. A run of the
            executable takes 0.56 to 0.58 s with a file, and 0.561 s with the
            first image alone. The gate passes two times; the tests (187),
            the gate of the 55 edit cases and the hazard gate pass.
      What is open after these parts, for the file of changes:
      - The apply is still 50 to 60 % of a build. Its trial evaluates each
        candidate that comes after the first change in the load order, before
        and after the edit (97 here: about 0.5 s). It does not know which
        candidates the edit can reach. This grows with the project: measured
        with the medium size of the generated project (36 units in each file
        group and not 8; `test/gates/changes.jl <work dir> medium`, one pass):
        433 candidates, about 6 ms for each one that the trial compares (2.7 s
        for an edit in the first file, 1.0 s when 145 are compared). An apply
        takes 0.5 to 4.9 s there, and a build 0.9 to 5.7 s; the gate passes,
        the files have 10 to 184 KB, and a run of the executable takes 0.66 to
        0.69 s with a file and 0.66 s with the first image alone (286 MB). The
        first build there: the normal build 196 s, the loaded process 87 s.
      - 57 functions of CompilerServer.jl compile in each build (0.15 s): the
        loaded process of the first build never ran an apply, so its image
        does not hold their code.
      - The command that writes the whole image when a file can not carry
        the edit, and that makes a new base when the file is large.
      - A server that stays and writes the file in a fork: it would apply
        only the last edit. The write of a package file in a fork is not
        tried.
      - The names: the loader writes the first world of a new partition,
        the mark of the methods that read the name, and the first world of
        the code of the file. The clean form is a change of Julia (the last
        row but one of section 4 of `docs/julia-changes.md`). Until then, a
        package file that the program loads after the file of changes is
        checked as if the new names were in the first image.
      - Not carried, and not seen as a difference by the gate: a docstring
        of a function (the table of the docstrings of a module is a value
        of the image). Carried and compared by the gate since step SD
        (2026-11-24).
      - The image of the first build holds CompilerServer.jl (246 MB against
        201 MB), and the first build needs the normal build before it (for
        the app folder and the store).
      - A large project is not measured.
      The trial compares only the candidates that the edit can reach (the
      owner, 2026-11-24, to the question "Do I make the trial compare only the
      candidates that the edit can reach?": "Yes"). Its parts, fixed before the
      work:
      - [x] R1. The measure: where the time of one candidate goes, in a build
            of the medium project (the edit of the body of a leaf function;
            the process of the changes 4.2 s, of that the apply 3.0 s; a
            profile with `perf`, 1999 samples for each second, 8 cores).
            - The copy of the process that does the trial has 60 % of the
              samples of the whole build. It evaluates 433 candidates two
              times, 2.8 ms for each evaluation. The largest part is the print
              of each result: the dispatch of calls with an unknown type
              (12 % of all samples), reads of fields by number (8 %), memory
              for boxed values (6 %).
            - The first image has no machine code for 35 of the 193 functions
              of the apply and of the file of changes. The copy does not
              compile (D3), so it ran 28 functions of the package in the
              interpreter: the loop of the trial and the functions around
              each evaluation, and not the print. With the compiler in the
              copy, the copy compiles 8 of them as roots (1.2 s), and the
              closures of each evaluation again (7.1 s in all).
            - The process itself compiles 133 functions in each build
              (0.39 s): 58 of the package, and 75 of Base for types of the
              package. 0.16 s of that was one function of the warm-up of the
              apply (`rc_warm`), which ran in each process. The warm-up now
              runs in the loaded process of the first build
              (`changes_base!`).
            - So the count of the candidates is the larger cost, as the plan
              said. The machine code of the package in the first image is a
              second cost, about 0.2 to 0.4 s for each build; it is open
              (below).
            - A copy can report the functions of the package that it ran in
              the interpreter (`rc_interpreted`), with the check of R3.
      - [x] R2. The rule (`rc_reach`, `src/reach.jl`). An item names the
            names of its text, and it gives names. A name is touched when a
            changed, new or removed item gives it, or when an item that names
            a touched name gives it. The trial compares a candidate only when
            its evaluation reads a touched name. As built:
            - What an item gives: its own name, and the name of each method
              that the program holds for it. A method of a function of another
              package (`Base.show(io, x::T)`), a constructor and a method of a
              callable object give the tracked types of the signature, and not
              the name of the function: most code names `show` or `length`.
              An expression that is no definition gives each name of its text
              that a tracked module binds.
            - Each candidate is reached (as before the rule) when a changed
              item is an `import`, an `export`, an `include`, a module or an
              expression that is no plain statement; when a changed method of
              a function of another package has no tracked type in its
              signature; when the ledger does not hold each file; when the
              rule throws.
            - A candidate that is an `eval` statement, or that can run a
              function that looks a name up when it runs (`RC_LOOKUP_NAMES`),
              is reached with each edit.
            - What the text does not show is found when the trial evaluates a
              change (`rc_reach_missing`): the methods that the evaluation
              defined, the constants that it bound, and the globals that its
              code can write. A name of these that is not touched ends the
              trial (the line `wide`), and the trial runs again with each
              candidate. A first form of the rule did this from the text: it
              reached 109 of 433 candidates for a body edit, because one table
              that load-time code fills touched each constant with a part that
              can change.
            - A fact of this Julia: `Type{T}` is a kind of its own
              (`Core.TypeEq`, `Core.TypeEgal`), and a walk over the types of a
              signature must enter it.
            - The limits: the rule works with names with no module and no
              scope, so a local or a field with the name of a tracked function
              makes the reach wider, never smaller. A value that code of
              another package holds and gives back with no tracked name is not
              seen; the rule for the candidates has the same limit.
      - [x] R3. The check of the rule: `RC_REACH_CHECK` (the option
            `--check-reach` of the process of the changes, the key
            `check_reach` of a request, the keyword `check_reach` of
            `check_chain`, on by default there). With it the trial compares
            each candidate as before, and it reports each candidate that
            differs and that the rule left out (`REACH MISS`). With it a copy
            also reports the functions of the package that it ran in the
            interpreter.
      - [ ] R4. The gates with the rule and its check, with the final code.
            Open: the harness guard on a quiet machine. The rest is done:
            - The 187 tests pass.
            - The gate of the 55 edit cases (43 applied, 12 refused) and the
              hazard chain pass with the check and with no check: no miss. 17
              of the 48 trials of the cases take each candidate, and 1 of the
              4 of the hazard chain; in one case the trial ran again after a
              `wide` line.
            - The gate of the file of changes passes: small with the check and
              a second pass with no check; medium with no check, with the
              check on a new build, and four more passes (the rule and each
              candidate in turn). No miss in any pass.
            - The gate of the image from a fork passes.
            - The harness guard has no clean result. The machine ran a CI job
              of another account (load average 12 to 17). Run 1: 2 of the 369
              checks failed, both in the row "taking back: the body of a leaf
              function" (5.7 s against 4.48 s of stock; start 95.1 ms against
              87.9 ms). Run 2, the same code: that row passed (3.61 s against
              4.55 s), and 17 other time checks failed (15 wall times, 1 CPU
              time, 1 start time). The 352 checks that are no time passed in
              both runs. The harness (`bench/run.jl`) does not run the apply.
              Run 3, with the final code (`20f5677`) on a calmer machine (load
              average 3.5 at its start, 8.4 at its end): 1 of the 369 checks
              failed, in a third row ("new worktree: another commit", 5.51 s
              against 5.09 s of stock; in five runs of before the rule the two
              were equal within 4 %). The one code of this part that a build
              of the harness runs is the load of the package by a writer:
              22 to 27 ms before the rule and after it (6 loads of each, in
              turn). So no run blames the rule, and no run is clean. A run on
              a quiet machine is open.
      - [x] R5. The measure with the rule, and the documents (section 11.3 of
            the architecture document, the status file).
            - The medium project (433 candidates), the rule and each candidate
              in turn on one first image, two passes of each; wall time from
              the start of the process to the linked file; 7 cores; load
              average 14 to 16. With the rule: 0.78 to 2.36 s for 8 of the 9
              edits with a change, and the apply 0.40 to 1.05 s. With each
              candidate: 2.30 to 7.18 s for the same edits, and the apply 1.88
              to 5.88 s. The body of a leaf function: 1.95 and 2.07 s against
              5.50 and 6.41 s.
            - The rule reaches 0, 1 or 7 candidates for these edits. The trial
              takes 0.11 to 0.37 s (with each candidate: 1.6 to 5.4 s).
            - The ninth edit, a file with a new name, changes an `include`
              line: each candidate, 4.14 and 4.26 s.
            - The small project, the second pass with the rule: 0.57 to 1.41 s
              for an edit with a change (before the rule: 0.55 to 1.78 s on a
              quiet machine).
            - What is left of a build of a body edit on the medium project
              (about 1.9 s): the start of the process and the write of the
              file at its exit 0.9 s, the apply 0.5 s, the compile of the
              invalid code 0.3 s.
      Open after this part:
      - The machine code of the functions of the apply and of its copy in the
        first image (R1): about 0.2 to 0.4 s for each build. The report of
        the interpreted functions is its guard.
      - Names with a scope or a module: the lowered code of a method has the
        exact global names.
      - An edit of an `include` line takes each candidate.
      Proposed decisions of this part (mine):
      - The image of the first build stays until a whole build: the binary of
        an edit is that image and the file. A whole build makes the base
        again when the file is large (the merged branch does it at 2 % of
        the code).
      - An edit that the file can not carry is not refused: the build writes
        the whole image for it (the fork way, about 20 s).

      An option to investigate (the owner, 2026-11-23: "We should also
      consider storing the inferred types, etc and other intermediate steps in
      1-5 as you mentioned if that makes the process faster. Add this to the
      plan as an option to investigate."). Not started.
      - What it is: the stages 1 to 5 of a build (start, load of the
        dependencies, evaluation of the source, workload, inference) leave
        their results only in the memory of the process that did them. The
        store keeps only the result of stage 6, the machine code. The option:
        the store also keeps results of the earlier stages, so that a later
        process takes them and does not make them again.
      - The results that a store can keep, by stage:

        | stage | its result | where it stands today |
        |---|---|---|
        | 3 evaluation | the objects that one top-level expression makes: methods, types, constants, the types of closures | the "definition part" of `docs/linked-products.md`: a design, not built |
        | 3 evaluation | the machine code that the top level itself runs (the JIT compiles 274 methods in a load of GenLow: 0.375 s of 0.47 s) | not kept; a code provider for the JIT could give it from parts (`jl_install_objects` of the branch) |
        | 4 workload | the list of the calls that the workload compiled | kept as statements in the executable build; a package writer runs the workload each time |
        | 5 inference | the typed code of each function, with its edges | step S5: a record holds the results of inference for the install; the hook `jl_set_typeinf_func` is in stock Julia |

      - What to measure first: the time of each stage alone, in a package
        writer and in the image process of an executable (inference is not
        measured alone yet), and then the time that each stored result saves.
      - How it joins the other work: with a fork, the loaded process holds
        these results in memory and a copy of it can write a product, so the
        cycle of one person does not need them from a store. A batch writer
        (an agent, a new worktree, a first build) has no loaded process, and
        there a store of these results is the way to skip the stages.
      - Decision point (the owner decides): after the measure, which results
        go into the store.

- [x] **SP. The measure on projectured** (the owner, 2026-11-24: "Yes, try
      projectured, as a measure only"). Done 2026-11-24; the two faults of
      CompilerServer.jl that it found and that are small are fixed in
      `20f5677`. Its parts, fixed before the work:
      - [x] P1. The Julia of CompilerServer.jl (1.15-DEV, the branch
            `pr-linked-products`) loads projectured: a worktree of projectured
            at `main` with a depot of its own; the resolve, the stock package
            files, the load of the package of the binary (`ProjecturedBuild`),
            one run of its workload. Each package that does not load, with its
            error. Measured 2026-11-24 on `main` 18d82a469:
            - The resolve passes with no network: only the versions of the
              standard libraries change. 339 packages, each with its source.
            - The stock package files of the binary package and of all that it
              loads: 149 files, 263 s wall with 5 writers on 7 cores, 8.0 GB
              peak of the job, 579 MB. No package fails.
            - The load from the package files: 5.0 to 6.2 s, 194 modules, 1.0
              GB resident.
            - The recorded calls of the binary package: 600 of 4,555 do not
              resolve. This is no matter of the new Julia: on stock Julia
              1.13.1, 596 do not resolve. The list is old on `main`.
            - **The workload of the binary did not run.** Its process passed
              21 GB and did not end (stopped by the cap in three runs). On
              stock Julia 1.13.1 the same workload ends in 244 s with a peak
              of 2,051 MiB. The live bytes of the heap grow from 0.4 GB to 6.9
              GB between 80 s and 200 s.
            - The cause: on Julia 1.15-DEV, `Type{T}` is no `DataType` (it is
              a `Core.TypeEq`). Six functions of projectured read the types of
              a method table by the test `argument isa DataType` for a
              `Type{T}` argument of a signature, and each answers an empty
              list: `collect_backend_types`,
              `collect_graphics_projection_types`,
              `_collect_session_explorer_entry_types`,
              `compute_loaded_settings_types`,
              `_collect_syntax_projection_types`, `collect_pivot_cell_views`.
              With no syntax projection and no graphics projection in the
              tables, each document takes the generic way.
            - The check of the cause, with no change of a file: a process that
              defines the six functions again with the test `Base.isType`
              (which holds on both versions). They answer 3, 32, 1, 7, 11 and
              6 types, and the workload ends in 231 s with a peak of 2,537
              MiB, with no failure.
            - The kernel tests on Julia 1.15-DEV: 5,262 pass, 3 fail, 2
              errors, 5 broken, in 71 s. The 5 that do not pass are the tests
              of `collect_backend_types` and of the supervised runs.
            - So projectured needs a port to Julia 1.15 before a binary of it
              is of use: these six tests at least. A whole run of its test
              suites on the new Julia is not done.
      - [x] P2. The package files after one edit of the body of a function low
            in the load order: stock against the writers with parts. Wall
            time, CPU time, peak memory, new parts. Measured 2026-11-24, one
            writer at a time on 4 cores, while the machine ran other work
            (load average 12 to 17):
            - The binary package loads 149 packages. 34 are packages of the
              repository; the writer with parts wrote each of them with no
              failure. The 115 others take 63 s with the stock writer.
            - The first build of the 34: stock 410 s wall, 735 s CPU, largest
              writer 7,315 MiB. With parts 616 s wall, 921 s CPU, 6,779 MiB;
              41,931 new parts, and 7,030 that an earlier package made.
            - The edit: the body of `set_clock_time!` of the kernel. 33 of the
              34 package files are stale. Stock 395 s wall, 703 s CPU, 6,937
              MiB. With parts 438 s wall, 387 s CPU, 6,567 MiB; 141 new parts,
              48,813 from the store.
            - So the parts save 45 % of the CPU time and no wall time: the
              stock writer runs LLVM on several threads, and a writer with
              parts does each other stage again (the load, the evaluation, the
              recorded calls, the check of the records). The largest package
              takes 110 s with parts against 131 s.
            - In three packages the wall time with parts was far above the CPU
              time (28 s against 11 s, 14 s against 2.5 s, 18 s against 1.7
              s): about 44 s of a wait whose cause is not measured.
            - The package files with parts load as the stock ones: 5.1 s for
              the 194 modules of the binary package.
            - For the scale: stock with 5 writers at the same time on 7 cores
              writes all 149 files in 263 s.
      - [x] P3. The executable `projectured`: the first build (the normal
            build with parts, then the loaded process and its first image),
            then one edit by the file of changes. Wall time and peak memory of
            each stage; the candidates of the trial and how many the edit
            reaches; the binary against its sources. Measured 2026-11-24 on 6
            to 7 cores, while the machine ran other work (load average 11 to
            20). The application is a package of the measure that loads the
            package of the binary and calls the command of the application.
            - The normal build with parts (`create_app_with_parts`): 2,025 s
              in two passes, 2,591 s CPU, the largest process 13,971 MiB. The
              stock build of the same application (PackageCompiler, one pass):
              1,007 s, 1,525 s CPU, 16,204 MiB, image 805 MB.
              75,238 new parts in the first pass, none in the second. The
              image has 834 MB, the app folder 1.6 GB, the store 1.9 GB. The
              executable runs: 0.86 to 0.93 s for a command with a wrong
              option.
            - The walk of the tracked sources: 924 files, 263,644 lines, 38
              packages, 1.3 s, no warning.
            - The loaded process, first try: it stopped after 13 s. A package
              that is not tracked (HTTP) had no package file for the flags of
              the process, so Julia loaded it from its source, and an image
              build runs no `__init__`: the library of MbedTLS was not ready.
              The stock build makes those package files first. With that step
              in the script of the measure (113 files, 41 s) the process
              passes. `changes_base!` has no such step: the test project has
              no such package.
            - The loaded process: 1,394 s. The load of the tracked packages
              from their sources 72 s; the first prepare 1,255 s for 148,683
              functions (the parts of the normal build do not serve it); the
              save in a fork 64 s. Resident 11.5 GB, and 25.7 GB at the peak
              of the job with the fork. The link 14 s. The first image has
              1,015 MB. The executable with it: 1.21 to 1.45 s for the same
              command.
            - The file of changes as built, for the edit of the body of a
              kernel function (`set_clock_time!`): the process takes 30.2 s
              (the apply 27.5 s, peak resident 4.4 GB), and it answers "whole
              image". Two causes, neither in the test project:
              - The rule of the reach took each candidate: 2,520 of 2,565
                compared, 24.5 s. The walk of the types of a signature counted
                each `where` level as depth and stopped at 12, so a closure
                with more captured variables had no name. Fixed (`reach.jl`,
                with a test).
              - The edited function has a docstring. The doc macro of Julia
                makes a hidden global (`#1#val`) at each evaluation, in stock
                Julia too. The selection takes it for a global variable with
                a new declaration. Open: a decision.
            - With those two points changed in the process only: the file is
              written. The kernel edit: 46.0 s (the apply 41.8 s), 541 KB. An
              edit of the message of the application command: 26.1 s (the
              apply 22.6 s), 377 KB; the executable prints the edited message,
              and a run takes 0.94 to 1.10 s. A new comment line (24 methods
              move): 5.5 s (the apply 3.3 s), 10 KB.
            - The rule of the reach gives no gain on projectured, also with
              the fix: 2,502 of the 2,565 candidates are reached with each
              edit, because the names that they read can reach a function
              that looks a name up when it runs (`getfield`, `getproperty`,
              `isdefined`, ...). The kernel reads fields with `getfield(x,
              :name)`. One candidate costs 10 to 15 ms, as in the test
              project. Open: a design.
            - Two more kinds of items have no name that bounds their callers:
              a `using` item holds the methods of the packages that its
              evaluation loaded (3 methods of an extension), and one method of
              `Base.convert` for a type of another package.
            - A fault of the gate, found here: a process of the changes that
              starts from a symbolic link of the image loads the file of
              changes of the build before, because Julia names its image by
              the real path. Two runs of the measure failed at the write for
              this reason, and passed from the first image alone. The gate of
              the test project had the same link; it uses a hard link now.
      - [x] P4. The report: each number beside the one of the merged branch
            (whole build, rebuild, start) and of stock, each fault with its
            cause, and what is missing for a replacement.

            | measure | the merged branch (its own plan, another day) | stock on Julia 1.15-DEV | CompilerServer.jl on Julia 1.15-DEV |
            |---|---|---|---|
            | the first build of the executable | 27 to 42 min, 26 to 28 GB | 17 min (1,007 s, CPU 1,525 s), 16.2 GB, image 805 MB | 34 min (the normal build, 14.0 GB) and then 24 min (the first image, 25.7 GB with the fork) |
            | the executable after an edit of a function body | 9.0 s | the first build again | 26 to 46 s with two points changed in the process; as built the answer is "whole image" |
            | the executable after a new comment line | not measured | the first build again | 5.5 s |
            | the package files after an edit of a kernel function body, one writer at a time | none of its own | 395 s, CPU 703 s | 438 s, CPU 387 s |

            - The start of the program was not measured in the way of the
              merged branch (60 ms). A run of the executable with a wrong
              option, which starts the process two times, takes 0.86 to 1.45
              s.
            - What is missing for a replacement, the largest first:
              1. Projectured on Julia 1.15: the six tests of P1, and a run of
                 its test suites there.
              2. The trial at this size: 2,565 candidates at 10 to 15 ms. The
                 rule of the reach must bound them on real code (a read of a
                 field with a literal name is no lookup of a name; names with
                 a scope), or one candidate must cost far less.
              3. The hidden global of a docstring: each edit of a documented
                 definition answers "whole image" now.
              4. The command for the whole image when the file can not carry
                 an edit (the goal that a build does not refuse). By the
                 numbers of the loaded process, the save and the link of one
                 image of projectured take 78 s.
              5. The first build: 58 minutes in two stages that do the same
                 work two times (75,238 parts, then 148,683 functions again;
                 stock needs 17 minutes for its one image),
                 and the package files of the packages that are not tracked.
              6. The package files in seconds: not built. The parts save CPU
                 time and no wall time.
              7. The builder of projectured (the recorded calls, the
                 stand-ins, the bundle, the launcher) is not joined to it.
              8. The memory: 11.5 GB for the loaded process, 25.7 GB with its
                 fork, 4 to 6 GB for a process of the changes.
      Rules of the measure (mine):
      - Nothing of projectured changes. The work runs in a worktree of its
        own, with a depot of its own under `/var/tmp`; both go away at the
        end.
      - A small local fault of CompilerServer.jl that stops a part is fixed on
        the branch `test-project-builds` and listed. A fault that needs a
        design stops that part: it is written down, and the measure goes on
        with the next part.
      - Each build is a bounded job. A build that needs more memory than the
        machine has free is reported and not forced.
      - The second large application is not part of the measure.
      What the measure left (2026-11-24): the worktree and its folders under
      `/var/tmp` are removed. No file of projectured changed. The logs of the
      runs are in the scratchpad of the session, not in a repository.
      Open after this step, for a decision of the owner (my order):
      1. The trial on real code: the lookup rule of the reach, or the cost of
         one candidate.
      2. The hidden global of a docstring in the selection of a file of
         changes.
      3. The command that writes the whole image by itself when the file can
         not carry an edit.
      4. The package files of the packages that are not tracked, as a step of
         `changes_base!`.
      5. The first prepare of the loaded process takes the parts of the
         normal build.

- [ ] **ST. The trial on real code** (the owner, 2026-11-24, to the question
      "Do I work next on point 2, so that the check of an edit on projectured
      compares only what the edit can change?": "Yes"). The measure of step SP
      found that 2,502 of the 2,565 candidates of projectured are reached with
      each edit, because the names that they read can reach a function of
      `RC_LOOKUP_NAMES`. Its parts, fixed before the work:
      - [x] T1. The measure on projectured: for each name of
            `RC_LOOKUP_NAMES` alone, how many candidates it reaches with each
            edit, and through which items (a macro, a function of the kernel).
            Measured 2026-11-24 on `main` with the fix for Julia 1.15 (the
            text, and the program loaded from its package files):
            - The text: 924 files, 24,343 items, 2,565 candidates: 2,171
              expand a tracked macro (1,184 type definitions, 616 methods,
              333 statements, 36 globals and constants), 326 are
              initializers, 70 are `eval` statements. 30 macros.
            - Each lookup name alone reaches 2,459 to 2,518 candidates
              (`names`, `eval`, `getfield`, `methods`, `include`, ...). The
              closure by names holds 10,200 names in each case. A chain:
              `@reference_case` names `==`; the project has a method of `==`
              whose text names `names` (a field).
            - The exact way does not help. In the lowered code of the 52,919
              methods of the program (the `GlobalRef`s: no local, no field),
              the code of `@document` can reach 24,922 of the 25,098 functions
              and types, through the functions that all code calls (the
              keyword call, `getindex`, `iterate`). From the one item with a
              sure lookup, the closure by names still reaches 2,517
              candidates.
            - So the call graph of a real program is one group, by names and
              by exact functions. A rule of the form "this candidate can
              reach X" answers yes for each candidate. The test project has
              no function with many methods, so the rule worked there. An
              edit of one method of a function with many methods
              (`print_document`) touches each caller of that function in the
              same way.
            - The macro candidates in another way: one expansion of all 2,171
              takes 1.46 s (0.64 ms each; `@document` 1.3 ms), against 10 to
              15 ms for an evaluation with its print. Two expansions of one
              text are equal for all 2,171 when the names that an expansion
              makes are numbered in the order of their first use (0.4 s for
              two expansions of each).
            - What the expansions do at the top level: methods, structs,
              exports and constants. 754 of the 2,171 run a call there: the
              583 of `@document` (a constant `IC<Name>` whose type holds the
              call `_get_cell_layout_value_type(T)`), 56 of `@gestures`, 40
              of `@theme`, 33 of `@compile_ahead`, 20 of `@content_view`, 10
              of `@domain`, 7 of `@settings`, 5 of `@reference`.
      - [ ] T2. The rule: what is a look-up of a name that no text shows. The
            model is written first (the head of `reach.jl`), then the code.
            After T1 this part can not be done as written: no rule of that
            kind bounds the candidates. What a second look found (2026-11-24):
            - The trial already compares a candidate that expands a macro by
              its expansion, and does not evaluate it (`rc_candidate_prints`).
              My first proposal for this part asked for that; it was there.
            - The cost is in how the copy runs. In a process that compiles,
              one pass over the 2,171 macro candidates takes 2.06 s for the
              expansions and 0.87 s for their prints (`rc_print`): 1.35 ms for
              each candidate. A plain hash of an expansion with numbered names
              takes 0.39 s for all.
            - In the copy of the trial, which runs code with no machine code
              in the interpreter (D3), the same work takes 4.2 ms for each
              candidate with the first image (the measure of step SP: 10.6 s
              for 2,520), and 16 ms in a loaded process with no image (3.9 ms
              for the expansion, 12.3 ms for its print, which is interpreted
              there).
            - An initializer costs 4.4 ms for its evaluation and 1.7 ms for
              the print of its value; a statement 18 ms and 16 ms (the loaded
              process with no image).
            - A gap of the trial, found by reading: 754 expansions run a call
              at their top level (a constant of `@document`). The trial
              compares the expansion, and not the value of that call. An edit
              that changes that value and not the expansion is not seen.
            - The largest cost, found by timers in the copy of a process that
              starts from the first image (the medium test project): after
              each evaluation that defines a method, the package walks the
              whole method table to find the new methods (`rc_settle!`,
              `rc_methods_defined`). One walk takes 9.1 ms with the 35,494
              methods of that process. An initializer with a closure costs
              5.9 to 7.0 ms for its evaluation and 0.04 ms for its print; a
              candidate that expands costs 0.40 ms for the expansion and 0.02
              ms for its print. With the method count of projectured a walk
              takes longer, and its statements (18 ms and 16 ms) have two.
            So this part becomes the cost of one candidate and the count of
            copies, by these proposed decisions (mine):
            - T2a. One walk of the method table for a run of evaluations: the
              initializers of the candidates up to the next change are
              evaluated first, one walk finds the methods of all of them
              (`RC_WAITING`, `rc_settle_waiting`), and then each result is
              compared. A statement stays a run of its own. The functions of
              the trial get their machine code in the first build
              (`changes_warm`).
              Done 2026-11-24, CompilerServer.jl `203376c`. The medium test
              project, the trial with each candidate (4 cores, a busy
              machine): the comparison of 433 candidates takes 1.36 s (before:
              2.96 to 3.25 s), and the copy runs 14 functions of the package
              in the interpreter (before: 33). The 190 tests pass, and the
              gates of the 55 edit cases, of the hazard chain and of the file
              of changes (medium, two passes) pass.
            - T2b. The print of an expansion is one hash for each expression
              (`rc_code_print`); a made name prints with no digits, as in
              `rc_print`. Done 2026-11-24, CompilerServer.jl `a0736f7`.
            - T2c. The trial works in several copies, each on a part of the
              candidates, where the order of the load allows it. Open. A
              candidate that differs in one copy is a change that the
              candidates of the other copies do not see, so the trial must
              then run again with that change.
            - T2d. The value of a call at the top level of an expansion is
              compared (the gap above): the value of a constant or of a global
              that holds a call, and a call (`rc_expansion_calls!`); a block
              with a condition or a loop is not. Done 2026-11-24,
              CompilerServer.jl `181a4f3`, 196 tests. No fixture of the gates
              has such an expansion: its check on real edits is T3.
            - Not measured on projectured after these parts: the first image
              needs about 26 GB for one hour, and the machine did not have
              that room on 2026-11-24 (other sessions held 24 to 28 GB). A
              run in a loaded process with no image shows no gain, because
              the copy interprets the print there (39 s, as before).
            - Open, by the numbers of the measured parts: the walks of the
              statements (70 candidates of projectured, each a run of its
              own), and the expansions themselves (2 s for one pass).
      - [x] T3. The check on projectured: a fixed list of 12 real edits (the
            body of a function in the kernel, in the platform and in a domain;
            a function that many call; a field of a struct; a constant; the
            body of a macro; a new method; a method of a Base function for a
            type of the project; a docstring; a new file line that moves
            code; an `include` line), each with the check of the rule: no
            candidate that differs is left out. For each: the candidates
            reached, and the time of the apply. Done 2026-11-24 with
            CompilerServer.jl `181a4f3`, each edit in a loaded process of its
            own with no image (3 cores; the copy of such a process is slower
            than the one of an image process, so the times are upper bounds):

            | edit | candidates compared | differ | the apply |
            |---|---|---|---|
            | the body of a kernel function (`set_clock_time!`) | 2,520 | 0 | 32.7 s |
            | the body of a platform function (`run_application_command`) | 1,264 | 0 | 19.0 s |
            | the body of a function of the git domain | 150 | 0 | 5.0 s |
            | a kernel function that 583 expansions call, the same value | 2,518 | 0 | 32.9 s |
            | the type of a field of a struct of the git domain | 150 | 0 | 5.9 s |
            | the value of a constant of the platform | 1,278 | 0 | 19.7 s |
            | the body of a macro (`@count_performance`) | 2,524 | 0 | 46.7 s (the trial ran two times) |
            | a new function | 150 | 0 | 4.6 s |
            | a new method of `Base.show` for a type of the project | 150 | 0 | 8.4 s |
            | a docstring | 150 | 0 | 4.7 s |
            | a new line that moves code | 0 | 0 | 2.6 s |
            | a new file and its `include` line | 139 | 0 | 4.8 s |

            - Each of the 12 was applied; none was refused, and the check
              named no candidate that the rule left out. The rule reaches
              2,502 candidates with each edit, so the count that is compared
              is the count of the candidates after the edit in the load order.
            - A thirteenth edit for T2d: the type function that the constants
              of `@document` call (`_get_cell_layout_value_type` for a
              `DataType`) gives `Float32` for `Float64`. The expansions stay
              equal. The trial found 4 candidates that differ, evaluated them
              again, and stopped at an error of projectured itself (a
              `Float64` written into a field that is now declared `Float32`):
              the apply refused the edit, as a whole load would fail. Before
              T2d the trial found no difference for this edit.
            - A first form of that edit changed the method for a value that is
              no type, which no constant calls: 0 differ, correctly.
      - [x] T4. The tests and the gates of the test project with the rule and
            its check (the tests, the 55 edit cases, the hazard chain, the
            file of changes on the small project in two passes). Done after
            each of T2a, T2b and T2d: 196 tests; the cases (43 applied, 12
            refused) and the hazard chain with the check and with no check;
            the file of changes on the small project in two passes, and on
            the medium project after T2a.
      - [x] T5. The numbers and the documents (the architecture document, the
            status file). The documents are written (CompilerServer.jl, the
            commit after `181a4f3`). The file of changes on projectured from
            a first image, measured 2026-11-24 23:05 to 23:56 (CompilerServer.jl
            `18de2a6`, Julia `27c6d4974d`, 7 cores, load average 2.5 to 4,
            wall time):

            | stage | measure | before the three changes of the trial |
            |---|---|---|
            | the normal build with parts | 1,755 s, CPU 2,228 s, largest process 14.1 GB | 2,025 s |
            | the loaded process | 1,120 s: load 63 s, first prepare 1,007 s (149,195 functions), save 45 s; resident 11.8 GB | 1,394 s |
            | the link | 12.1 s | 14 s |
            | a file of changes, the body of a kernel function with a docstring | 30.8 s from the start of the process to the written file; the apply 27.9 s, of which the trial 25.5 s; compile again 0.8 s; selection 0.2 s; peak resident 4.0 GB; file 194 KB | 46.0 s, with two points changed in the process |
            | the same with the check of the rule | 30.5 s; 2,520 candidates compared | |
            | a file of changes, a new comment line | 4.2 s; the apply 2.4 s; peak resident 1.1 GB; file 10 KB | 5.5 s |
            | a run of the executable with a wrong option | 0.83 to 0.95 s | 0.94 to 1.45 s |

            The trial of the body edit compares 2,468 of the 2,565
            candidates: 11.7 s for the prints of before the edit, and 13.3 s
            for the evaluation of the edit with the prints of after it. That
            is 4.7 ms for each candidate in each of the two halves (the
            medium test project: 1.5 ms). What these 4.7 ms are is not split
            by a measure. Two changes can take most of the 25 s, and neither
            is built:
            - The prints of before the edit are the same for each edit,
              because each process of the changes starts from the same first
              image. The loaded process can make them once, and the image
              can hold them (mine, not decided).
            - Part T2c: several copies of the process do the second half.
      Rules of this step (mine):
      - Projectured runs with its fix for Julia 1.15 (below). No file of it
        changes; the edits of T3 live in a worktree that goes away.
      - The apply of T3 runs in a loaded process with no image: the first
        image costs 58 minutes, and the apply is the same code. The file of
        changes is not measured again in this step.
      - The hidden global of a docstring (point 3 of the report) is no part of
        this step: it concerns the selection after the apply.

      The fix of projectured for Julia 1.15 (the owner, 2026-11-24: "Also, you
      can fix projectured to make it work on 1.15, and push the fix. I assume
      it's small."): the six tests of P1 become `Base.isType(argument)`, on a
      branch of projectured, with the land run of its `CLAUDE.md`.
      State 2026-11-24 18:45: the fix is commit `2bea48e98` on the branch
      `julia-115` of projectured (the six tests, and the test of the
      supervisor, which defined `include` in a module that has one on a newer
      Julia). It is not on `main`.
      - Julia 1.15-DEV: the kernel tests pass (5,330 pass, 5 broken), and the
        workload of the binary ends in 227 s with 2.4 GB.
      - Julia 1.13.1: each of the six functions answers the same list with
        the test of before and with the fix (3, 32, 1, 7, 11, 6 types).
      - The land run (766 parts, 1h12m): 3,491,661 pass, 10 fail, 2 errors, in
        four parts: the guard of the exports (`GestureModule.jl:37`), the
        guard of the documents (two links to a plan that moved to
        `plan/done`), the edges between slices (screen, focus, clipboard),
        and the display of an editor with tabs. The fix touches none of these
        files, and the two guards fail the same way on `main` with no fix.
      - The fast parts of the second repository against the branch: 265
        parts, 42,810 pass, no failure.
      - `main` moved by 13 commits of another session at 18:38 (they touch no
        file of the fix), and it has 16 commits that are not pushed. So the
        land and the push wait for the word of the owner.
      Landed and pushed 2026-11-24 19:05 (the owner, to "Do I rebase the fix on
      `main` and land it there now, and leave the push of `main` until you
      approve the 16 commits of the other session?": "Yes, I agree and also
      push"): the fix is `71376740f` on `main` of projectured, after a rebase
      on `7870ffc4a`, and `origin/main` is at `71376740f` with the 16 commits
      of the other session. The calls of the kernel test package are recorded
      again after the land, as the rules of projectured ask: 4,616 calls,
      commit `aea74aa7a` on `main`, pushed at 20:10 by the word of the owner
      ("Yes"). The worktrees, the depots and
      the branches of the fix are removed; the depot of the package files for
      Julia 1.15 (`/var/tmp/projectured-julia-julia-115-depot-v115`) stays for
      the measures of step ST.

- [x] **SD. A documented definition in a file of changes** (the owner,
      2026-11-24, to the question "Do I make the file of changes leave out
      that hidden global?": "Yes"). Each edit of a definition with a docstring
      answered "whole image": the doc macro of Julia makes a hidden global
      (`#1#val`) at each evaluation, and the selection took it for a global
      variable. Its parts, fixed before the work:
      - [x] D1. The selection leaves a global variable with a hidden name of
            a macro expansion (`#<number>#<name>`) out, when no method of the
            session names it. A hidden global that a method names stays a
            reason for the whole image. The check of the methods is mine: the
            name alone does not prove that no code reads the variable, because
            a function that the same expansion defines can read it.
            Done 2026-11-24 (CompilerServer.jl `18de2a6`):
            `changes_hidden_name`, `changes_named_by`. Facts of Julia
            1.15-DEV, from a probe: a top-level assignment of an expansion to
            a variable of its own makes a global of the kind "global" with the
            name `#<number>#<name>`; a variable that the expansion declares
            with `global` keeps its plain name; a method reads such a global
            through a `GlobalRef`, and writes it with
            `Core.setglobal!(module, :name, value)`, so the write names it
            with a quoted symbol.
      - [x] D2. The file carries the docstrings of the session. This part is
            mine, found in the work: a docstring is data in the store of its
            module, and the file carried only code and names. With D1 alone,
            the product keeps the old text of an edited docstring and has no
            text for a new documented function. Before D1 the answer "whole
            image" hid this. Done 2026-11-24 (`18de2a6`): the list `DOCS` of
            the module of the changes holds each docstring that no image
            holds, with its module, its binding and its signature
            (`changes_docs!`), and the install puts it into the store of its
            module (`changes_install_doc!`). The store of a module with no
            docstring in the image is a new constant of the module, and the
            file carries it as a name.
      - [x] D3. The tests: the selection in the test process; a docstring
            case in the test that writes and loads a file; two cases of the
            changes gate (a new function with a docstring, the text of a
            docstring), for which the answer "whole image" is a failure.
            Done 2026-11-24: 209 tests pass (196 before). The gate also
            compares, for each edit, the docstrings of the project in a
            process with the image and the file with those of a session from
            the edited sources. It passes on the medium project with a new
            first image, in two passes (with the check of the rule of the
            reach, and with the rule), 14 cases each. Wall time from the
            start of the process to the written file, second pass: a new
            function with a docstring 0.49 s, a new text of the docstring of
            a struct 0.79 s.
      - [x] D4. The documents, and the time on projectured with no change in
            the process. The run is that of part T5 of step ST: one run from
            a first image. The architecture document is written (`18de2a6`).
            Measured 2026-11-24 23:55 with the package as it is at `18de2a6`:
            the edit of the body of `set_clock_time!` of the kernel, which has
            a docstring, gives a written file in 30.8 s (1 docstring in the
            file, 1 hidden global left out; before: the answer "whole image"),
            and the executable with the first image and the file runs.
      Found in this step, and open:
      - An edit that removes a docstring gives a written file, and the
        program keeps the docstring (a probe on the medium project: 24
        docstrings in the program, 23 in a session from the edited sources).
        The apply removes the methods of a definition and not its docstring.
        This was so before this step, and it is the same in a loaded process.
      - The process of the changes prints the stock warning "Replacing docs
        for ..." when the apply evaluates a documented definition again.
      - A new text of the docstring of a struct compiles 14 specializations
        again (0.10 s on the medium project), as an edit of its constructors
        does: the apply evaluates the item again.

- [x] **SE. One command gives the executable** (the owner, 2026-11-24, to
      the question "Do I build that command next, so that one command always
      gives the executable and reports which way it took?": "yes"; and the
      goal of 2026-11-24 that a build does not refuse). Today the pieces are
      scripts of `bench/` and of the gate: the normal build, the loaded
      process with its fork, the link, the process of the changes. For an edit
      that a file of changes can not carry, the process answers "whole image"
      and the caller must build that image. Its parts, fixed before the work:
      - [x] E1. The apply keeps the docstrings as a new load of the sources
            gives them (the fault found in step SD): the docstrings of an
            expression that the edit removes or replaces go, and the docstring
            of an expression that moves gets its new line. A docstring
            records the file and the line of its expression, so the apply
            finds it by its place. The file of changes carries the removals.
            Done 2026-11-25 (CompilerServer.jl `6b41ad9`). Facts:
            - The line that a docstring records is the first line of its
              expression, in the image and in a session from the sources (a
              probe).
            - The docstrings of the expressions that left or that the edit
              replaces go at the start of the apply, before a line moves and
              before an evaluation: a new line of one expression can be an
              old line of another. An expression that is evaluated again as it
              is loses its docstrings just before its evaluation.
            - Stock `doc!` adds a second docstring where it must replace one,
              when the signature of the method is equal but not `===`. The
              removal by place takes the key of the store itself, so it does
              not depend on this.
              Corrected 2026-11-30, from a session on the faults of stock
              Julia: the note here said "a new object at each evaluation",
              which is too wide. `===` on two signatures compares their
              structure and the names of their type variables. On the Julia
              of CompilerServer.jl (1.15.0-DEV.911), two evaluations of one
              text give two objects that are `===`, for a named variable and
              for a variable with no name (`#s5` in both). The signatures
              are `==` and not `===` when the variable has another name
              (`where T`, then `where S`) or the signature another spelling
              (`<:Real`, then `where T<:Real`). On 1.12 and 1.13 a variable
              with no name also differs between a cache file and a session
              (`#s3` and `#s7`, the measure of that session). The cause is
              the open issue JuliaLang/julia #58630: the store of the
              docstrings is an `IdDict` keyed by the signature.
            - Limits: a docstring that a macro of the project makes records
              the place of the macro; the file of changes does not carry a new
              line of a docstring.
            - The test compares each docstring (binding, signature, text,
              file, line) of a process that applies an edit with a process
              that loads the edited sources. 212 tests pass; the gate of the
              file of changes passes on the medium project with the edit "a
              docstring that leaves", in two passes of 15 cases.
      - [x] E2. The command in the package (`executable_build`): with no first
            image it makes the first build (the normal build with parts, the
            loaded process, its fork, the link). Else it runs the process of
            the changes, and by its answer: it links the file and puts it
            beside the image; or it removes a file of before, when the
            sources are those of the image; or it makes the first image again
            from the sources of now, by itself (after a change of a project
            file: the normal build too). It records each build with its way
            and its reason, and it answers them.
            Done 2026-11-25 (`6311994`, `src/executable.jl`). Facts:
            - The state is in `<app_dir>.build` (the store, the base folder,
              the work folders, `inputs.toml`, `builds.txt`): the normal build
              of PackageCompiler removes the app folder.
            - The children run with the project of the application, then this
              package, then the standard libraries in the load path.
            - The inputs that the command checks itself: the manifest of the
              application, the workload, the statements, the options, Julia,
              and the sources of this package (the first image holds its
              code). The process of the changes checks the project files of
              the tracked packages.
            - A failure of the process of the changes gives the whole image
              too, with the exit code and the log as the reason. A failure of
              the loaded process raises: no slower way is left.
            - The image writers get the count of the threads that the process
              can use (`jl_effective_threads`), not the count of the machine:
              32 threads in a job of 4 cores took more than 8 GB in the fork.
      - [x] E3. The gate of the command, on the test project: an edit that a
            file carries, a comment, edits that need the whole image (a new
            global variable, an `export`, an edit that the apply refuses), and
            then a small edit again, which must give a file. For each one the
            executable gives the output of its sources, and the way is the
            expected one.
            Done 2026-11-25 (`test/gates/executable.jl`): a chain of 14
            builds of the small project, each in a process of its own (6
            cores, a machine with other work, wall time of the command):

            | build | way | time |
            |---|---|---|
            | the first build | first | 243.6 s: the normal build 170.2 s, the loaded process 68.8 s, the link 3.5 s |
            | no edit; the sources of the first build again | nothing | 0.5 to 0.8 s |
            | the body of a leaf function; a new function | changes | 1.3 to 1.6 s |
            | a new global variable; an `export`; a new signature of a C entry (refused by the apply); a base folder with no state (the process fails) | whole | 64.6 to 65.6 s: the loaded process 59.8 to 60.7 s (its prepare 45 to 47 s), the link 3.8 s |
            | a changed workload | first | 121.4 s: the normal build 58.1 s (each part holds), the loaded process 59.1 s |

            After each whole image and after the second first build, a body
            edit gives a file of changes again. After each build the output
            of the executable and the docstrings are those of a session from
            the sources of now. The 220 tests pass.
      - [x] E4. The package files of the packages that are not tracked, made
            before the loaded process with its flags (point 4 of the list
            after step SP): a real project needs them, the test project has
            no such package.
            Done 2026-11-25 (`6311994`): the command reads the manifest (no
            Pkg), and a process with the flags of the loaded process makes the
            file of each package that has none for these flags. Only the read
            of the manifest has a test; the run on projectured (E5) is the
            first run of the process.
      - [x] E5. The documents and the numbers; a run of the command on
            projectured (the first build, an edit that gives a file, an edit
            that gives the whole image).
            Done 2026-11-25 (run of 00:46 to 01:49, CompilerServer.jl
            `6311994`): four calls of the command, each in a process of its
            own, with `-O3 -g1` and 6 image threads, in a job of 7 cores on a
            machine with other work (load average 2.4 to 7.2). The time is
            the wall time of the command; the memory is the largest resident
            size of one process of the command.

            | sources | way | time | memory |
            |---|---|---|---|
            | no first build | first | 2,768.6 s: the normal build 1,782.1 s, the loaded process 973.2 s (load 60.4 s, prepare 862.6 s, save 46.7 s), the link 12.2 s | 16.1 GB |
            | a new body of a kernel function that has a docstring (`set_clock_time!`) | changes | 31.5 s: the process of the changes 31.4 s (the apply 28.2 s, of which the trial 25.9 s), the link of the file 0.02 s | 4.0 GB |
            | a new global variable and a function that reads it, in the same file | whole | 937.2 s: the process of the changes 29.4 s (it answers "whole image"), the loaded process 887.4 s (load 59.9 s, prepare 775.6 s, save 49.0 s), the link 19.3 s | 16.1 GB |
            | a new body of the kernel function again | changes | 32.0 s: the process of the changes 32.0 s, the link of the file 0.02 s | 4.0 GB |

            Facts:
            - Each call took the expected way, and none refused. The reason
              of the whole image names the change: "a change that a file of
              changes does not carry: C2 Clock.jl:135 measure_added_global".
            - After the whole image, the next small edit gives a file of
              changes again, in the same time as before it.
            - A process with the image after the last call holds the edits of
              the calls 2 to 4: the new function gives the value of the new
              global variable (41), the body of `set_clock_time!` is that of
              the last edit, and the function has one docstring with the line
              of the sources.
            - After each call the executable starts and answers a wrong
              option in 0.9 to 1.2 s (wall time of one run).
            - The whole image takes one third of the first build, and 53 % of
              the normal build alone. Its cost is the prepare of the loaded
              process (776 of the 937 s): a new process compiles each
              function of the image again. A loaded process that stays would
              compile only the new code; the command keeps none.
            - A small edit takes 32 s, and 26 s of them are the trial of the
              apply (2,468 of 2,565 candidates compared, in two halves: 11.9
              s for the prints of before the edit, 13.4 s after it).
            - The memory of the job (each process, and the file cache that
              the kernel counts for it) reached 31.7 GB under a cap of 34 GB.
            - The package files step (E4) made no file in these calls (0.3
              s): the normal build of the first build makes them in its first
              minute (156 files with no native code), and a process with
              `--pkgimages=no` takes such a file for each optimization level.
              The step works when the files are absent. A run of the step
              alone with an empty depot, on 4 cores: 44.9 s, 117 files (of
              the 157 packages that are not tracked, 10 are in the image of
              Julia and 30 are standard libraries with a file in Julia
              itself); a second run made none in 0.2 s.
      Mine, and open for the owner after this step: the command line. The
      verb `build` of `julia -m CompilerServer` still runs the front of the
      first plan (`src/driver.jl`: a server applies the edit, and stock
      PackageCompiler builds the whole application again; it raises on a
      refusal). The new command is a function; whether it takes the place
      of that front is a decision.

- [x] **SS. The trial keeps the results of the image** (the owner,
      2026-11-25, on three ways to make a small edit faster: "builld the
      first, test the third, the second I'm not sure about, keeping 4GB
      resident is too much."). The three ways, as I named them to the owner:
      1. Store the result of each form of before the edit. The trial computes
         it again for each edit today: 11.9 of the 32 s of a small edit of
         projectured. **To build.**
      2. A process that stays between the edits, with the loaded image and
         the parsed sources. **Not built**: about 4 GB resident for
         projectured is too much.
      3. A record, for each form, of the functions that its evaluation ran,
         so that the trial evaluates again only a form that ran a changed
         function. **A probe only**; a Julia change for it needs a decision
         of the owner.

      The design of way 1 (mine). The result of a form in the program of the
      image is a property of the image. A process from the image computes it
      one time, after the image is linked, and writes it into the base folder.
      The trial of each edit reads it. Nothing stays in memory between edits.
      The parts, fixed before the work:
      - [x] K1. A result is the same number in each process from one image.
            Today a print numbers a module, a type name and a method in the
            order in which the process sees them first (`rc_identity`). An
            object of the image gets its place in the image as its number; an
            object that the process made keeps a number of the process.
            Done 2026-11-25 (CompilerServer.jl `074d40c`). Facts:
            - The place is the distance of the object from the module `Core`
              in the system image (`rc_image_place`), as an odd number; a
              number of the process is even. Julia master gives both reads
              (`jl_object_in_image`, `jl_external_blob_index`): no Julia
              change.
            - An object of a package image has no such place (another
              mapping in each process); it keeps a number of the process. A
              process of the changes has one image, so each object of the
              project has a place.
            - Each other part of a print was the same in each process before:
              names by their text, numbers by their bits, a `Dict` by a sum.
            - A test starts two processes that see the objects in another
              order: the prints are equal.
      - [x] K2. The results process and the file of the results: a process
            from the image settles each `eval` statement, computes the
            results of each candidate as the first half of a trial does, and
            writes them with a key for each form (its file, its module, its
            expression with its lines). The command runs it after each first
            image and after each whole image. A failure of it stops no build.
            Done 2026-11-25 (`074d40c`: `rc_results!`, `rc_image_results`,
            `changes_results`, `executable_results!`). Facts:
            - The first half of a trial is one function now
              (`rc_first_half!`); the results process calls it for each
              candidate with no change, in a copy of the process, as a trial
              does. The file is `results.txt` in the base folder, with the id
              of the image in its first line.
            - The key is a hash of the file, the module path, what the trial
              compares of the form (its expansion, its initializer, a
              statement), and the parsed expression with the lines counted
              from its first line. Lines above a form do not change its key;
              a new line inside it does. Two forms of one key in one file
              have no key: only the place tells them apart.
            - The results process reads the copies of the sources of the
              image, not the files of now: an edit can come while the build
              runs.
      - [x] K3. The trial takes a result of the file in place of its first
            half, for each form whose key the file holds; it computes the
            others as today (a form with a new place, a generated function).
            An option of the process of the changes computes each result too
            and reports each one that differs from the file; the gates run
            with it.
            Done 2026-11-25 (`074d40c`: `RC_STORED`, `RC_STORED_CHECK`, the
            option `--check-stored`, `check_stored` of `executable_build`).
            Facts:
            - The state of the results: the results process runs each
              statement one time before the prints, as a trial does for the
              statements that the edit can reach. A trial that takes results
              runs each statement that the edit left as it is, so its copy
              has the state of the results.
            - A generated function has no stored result: its part of the
              trial needs the specializations of the process.
            - A result that depends on the process (its id, the time, a
              random number) differs between the two processes. The trial
              then takes the form as one that differs, at each edit. The
              check reports such a form ("STORED MISS"). Not built: a store
              that keeps only a result on which two processes agree; the
              measure on projectured decides whether it is necessary.
      - [x] K4. The tests and the gates (the file of changes on the medium
            project, the chain of the command), with the numbers of the test
            project.
            Done 2026-11-25. The 236 tests pass (16 new: the place of an
            object, two processes, the key of a form, the file of another
            image, and a trial that takes results: with the check, with no
            results, and with a wrong result that the check reports). The
            gate of the file of changes passes on the medium project in three
            passes of 14 cases: each candidate with both checks (no stored
            result differs); the rule with the results; the rule with no
            results. The gate of the command passes its 14 builds with both
            checks, and each first image and each whole image has its
            results. Numbers of the medium project (433 candidates, 325
            results; the other 108 are generated functions; 6 cores of a
            machine with other work):
            - The results process: 0.6 to 0.9 s, of which the evaluations
              0.4 to 0.5 s.
            - The first half of the trial of "a file with a new name" (289
              candidates compared, 217 from the file): 0.01 s with the file,
              0.25 s with no file. Each other edit of the gate reaches 0 to
              7 candidates, and its first half takes 0.00 to 0.03 s in both
              ways: the rule of the reach leaves nothing to gain there.
            - The command: the first build 248.0 s (243.6 s before), a whole
              image 64.8 to 66.5 s, a file of changes 1.3 to 1.6 s: as
              before.
      - [x] K5. The measure on projectured: the four calls of step SE again,
            and one call with the check of the stored results.
            Done 2026-11-25 (run of 14:02 to 15:03, CompilerServer.jl
            `074d40c`): five calls of the command, each in a process of its
            own, with `-O3 -g1` and 6 image threads, in a job of 7 cores with
            a cap of 29 GB on a machine with other work (load average 3 to
            4). The time is the wall time of the command; the memory is the
            largest resident size of one process of the command.

            | sources | way | time | memory | before (E5) |
            |---|---|---|---|---|
            | no first build | first | 2,679.3 s: the normal build 1,678.3 s, the loaded process 974.3 s, the link 11.9 s, the results process 13.6 s | 16.3 GB | 2,768.6 s |
            | a new body of `set_clock_time!` | changes | 17.9 s: the process of the changes 16.8 s (the apply 14.7 s, of which the trial 12.4 s: the first half 0.9 s, the second half 11.0 s) | 2.7 GB | 31.5 s, 4.0 GB |
            | the same edit again, with the check of the stored results | changes | 29.5 s (the trial 24.8 s: each result computed too) | 4.0 GB | |
            | a new global variable and a function that reads it | whole | 910.5 s: the process of the changes 16.0 s, the loaded process 866.0 s, the link 13.1 s, the results process 14.4 s | 16.1 GB | 937.2 s |
            | a new body of the kernel function again | changes | 18.1 s | 2.7 GB | 32.0 s |

            Facts:
            - The results process takes 13.1 s after the first image and 13.9
              s after the whole image (the evaluations 11.5 and 12.3 s). The
              file holds a result for each of the 2,565 candidates, in 106
              KB.
            - No stored result differs: the check computed each of the 2,468
              results that the trial took, with 0 reports. So no result of
              projectured depends on the process. The store that keeps only
              a result on which two processes agree (K3) is not necessary,
              and I did not build it.
            - A small edit takes 18 s in place of 32 s. The first half of the
              trial takes 0.9 s in place of 11.9 s; what is left there is the
              run of the statements and the copy of the process.
            - The second half of the trial is the largest part that is left:
              11.0 of the 17.9 s. The other 6 s are the start from the image,
              the read of the 924 files (1.3 s), the apply and the write of
              the file of changes.
            - Each call took the expected way, and the executable starts
              after each (0.8 to 1.0 s for a run that answers a wrong
              option).
            - The memory of the job (each process, and the file cache that
              the kernel counts for it) reached its cap of 29 GB with no
              kill.
      - [x] K6. The probe of way 3: what stock Julia gives for a record of
            the functions that the evaluation of a form ran, what it does not
            give, and what a Julia change would be. No Julia change is built.
            Done 2026-11-25 (scripts of the session, no code in
            CompilerServer.jl; the facts are in `docs/architecture.md`, "A
            record of what a form ran"). Facts, stock Julia 1.15-DEV:
            - Compiled code lists what it calls with no dispatch, the choices
              of the compiler and its globals (`CodeInstance.edges`), and
              Julia marks it invalid after a redefinition, also through
              callers. This part of a record is complete with no change.
            - A dynamic call has no record for each form. The dispatch trace
              (`jl_force_trace_dispatch_enable`) marks a callee only on the
              slow path of the lookup; a call that the call-site cache serves
              gets no mark (0 of 1,002 calls at a warm call site).
            - A macro call of the runtime gets no mark
              (`jl_invoke_julia_macro` looks up with `for_call = 0`), and a
              global that the interpreter reads has no record.
            - The union over all candidates can be measured in one process,
              as a lower bound. Medium test project: 216 of 5,239 tracked
              methods. Projectured: 947 of 52,921 tracked methods (1.8 %),
              425 of them by a dynamic call; the evaluations take 13.2 s in
              a process of 1.1 GB. One candidate alone reaches 0 to 123
              tracked methods (5 candidates at equal distances in the list).
            - `set_clock_time!` is outside the set. With a complete record,
              the trial of that edit evaluates no candidate: the second half
              (11.0 s) goes away, and the edit takes about 7 s (mine, from
              the split of K5; not measured).
            - A complete record needs a Julia change (a sketch, not built):
              a switch that makes the lookup of a call pass the call-site
              cache by, and that lists each method instance that a dynamic
              call, an `invoke` or a macro call enters, and each global that
              the interpreter reads. It needs the decision of the owner
              (PD7).
            - The other way to make the second half short is part T2c
              (several copies of the process do it); it needs no Julia
              change, and it does not remove the work.
      - [x] K7. The documents and the numbers.
            Done 2026-11-25 (CompilerServer.jl `97cb7ba`):
            `docs/architecture.md` has the two blocks ("The trial takes the
            results of the image", "A record of what a form ran") with the
            numbers of the medium project and of projectured.

      Open after this step, for the owner: whether the record of way 3 gets
      its Julia change. No process stays between edits (way 2 is not
      built). Answered 2026-11-25: step SU.

- [x] **SU. The record of what a form used** (the owner, 2026-11-25, on
      the question "Do I make the Julia change for the record?": "yes, make
      the Julia change for the record"). The second half of the trial
      evaluates each candidate that the rule of the reach can not leave out:
      11.0 of the 17.9 s of a small edit of projectured. With a record of
      what the evaluation of a candidate used in the program of the image,
      the trial leaves out a candidate whose record holds nothing that the
      edit changed.

      The design (mine; the owner approved the Julia change, not each
      point):
      - **The Julia change** (change 26). While a process sets a holder
        (`jl_set_use_record`), the runtime puts into its table each thing
        that running code uses by a decision of the runtime:
        - the method instance that the lookup of a call finds (a dynamic
          call, a macro call, `invoke`), and a top-level thunk that the
          runtime compiles;
        - the binding that the interpreter reads, and the binding that
          `getglobal` or `isdefinedglobal` finds by its name;
        - the module whose names a call lists;
        - the type of the function whose methods a reflection call reads
          (`methods`, `hasmethod`, `which`, `applicable`).
        The lookup of a call has no new test on its fast path: the set of
        the holder clears the call-site cache, so the first call of each
        site passes the slow path, where the test is. The call sites of the
        interpreter pass their own cache by while a holder is set. The
        table is the storage of an `IdDict` (`jl_eqtable_put`), so each
        object is in it one time.
      - **What compiled code calls with no dispatch needs no record.**
        Julia marks compiled code invalid after a change of what it calls
        or reads, also through callers (fact of K6). The process of the
        changes has the code of the image with its back edges, so the trial
        reads that mark (`max_world`) on the code of a recorded method
        instance.
      - **The results process makes the record.** It evaluates each
        candidate with the holder set, and with the interpreter for a
        method that has no compiled code (`compile_enabled` min, in its
        copy), so such a method records its calls one by one. It writes a
        file `record.txt` beside `results.txt`: a list of entries, and for
        each form the entries of its evaluation. An entry names an object
        of the image by its place (K1): a method instance, a method (for an
        instance that the process made), a binding, a module, the type of a
        function. A binding that the process made is named by its module
        and its name.
      - **A form is open** (the trial evaluates it at each edit) when its
        record can not bound it: it ran a top-level expression that Julia
        compiled, it ran code that the process compiled before the record
        started, it read a docstring, or it used a thing of the program
        that has no place in the image.
      - **Type inference at run time** (changed 2026-11-25, after the first
        gate run: 201 of the 325 forms of the medium project were open for
        it). A comprehension asks inference for its element type
        (`Base._return_type` in `collect`), and the type of the result can
        hold the answer. Inference reads the methods of each function that
        the inferred code can call: those queries are entries of the
        record. It also takes what an earlier inference of the process
        found, so a form with inference depends on each query of the whole
        results process. Such a form gets one shared entry, which is touched
        when a query entry of any form is touched, and when a change defines
        a function that had no method.
      - **Code that the results process compiles** (changed 2026-11-25,
        after the second gate run). A copy of a process compiles a function
        that the interpreter can not run (a function with a `ccall`), with
        inference of its own. The record of the form has no list of what
        that code calls with no dispatch. But the inference of that code ran
        in the results process, so its queries are in the record: a form
        that ran such code gets the shared entry too. For that, the record is
        on from the start of the results process to its end, also between
        the forms. A method instance that has valid code in the image (with
        machine code or only what inference found) needs no such entry: Julia
        marks that code invalid in the process of the changes.
      - **The walk over the edges of compiled code** (added 2026-11-25
        by the rule that part U5 fixed before the measure: 749 of the 2,565
        forms of projectured were open, 29 %). Each of the 749 has a
        docstring: its evaluation prints the warning "Replacing docs" of
        Julia, and the log code of that warning (`IOContext(::IOBuffer,
        ::IOStream)`) was compiled when the process started, by a warning of
        an `__init__` function, before the record can start. The record of a
        form that ran code that the process compiled now holds an entry for
        each edge of that code (a callee, a binding, the signature of a call
        with no one method), through each callee that the process inferred
        too (`rc_code_entries`, with `ForwardToBackedgeIterator` of the
        compiler: the edges are what Julia keeps back edges for). A callee
        with valid code in the image ends the walk. When an edge has no
        entry, code that is newer than the start of the record gives the
        shared entry, and older code opens the form.
      - **The function of a keyword query** (added 2026-11-25). Julia has
        one function for each call with keywords (`Core.kwcall`), and the
        function of the call is the third type of the signature. A query
        entry by the type of the first one was touched when the code of any
        keyword method ended. The Julia change now records the tuple type of
        a query, and the record has entries for a keyword query by the
        function of the call (`K`, `L`).
      - **The instance whose code runs.** For a method instance with no
        machine code, Julia can run the code of another instance of the
        method (the one of its compilable signature). The lookup of the call
        does not name that one, so the Julia change records it where the
        runtime selects the code (`_jl_invoke_compile`). Found on the medium
        project: 3 to 9 of 108 equal forms were open, another count in each
        run.
      - **The trial** spares a candidate (no evaluation; its result is the
        stored one) when all of these hold: the rule of the reach is not
        "whole"; each change that the trial evaluated before the candidate
        is a method definition; no candidate differed before it; the
        candidate has a stored result and a record that is not open; and no
        entry of the record is touched. An entry is touched when:
        - a method instance or a method: a method that a change defined or
          removed has a signature that meets its types (`typeintersect`),
          or code of the instance that was valid before the changes is
          invalid now;
        - a binding: its partition of before the changes has an end;
        - a module: it has another count of names;
        - the type of a function: a method that a change defined or removed
          is a method of such a function.
      - **A change of another kind ends the rule.** After the evaluation of
        a change that is no definition of a method or of a macro, after a
        statement that differs, and for a removal of another thing, the
        trial goes on as today (the rule of the reach alone): what such an
        evaluation writes into the program has no record. A candidate that
        differs is a change of the queue; when it is a method, the rule
        holds.
      - **The check** (`--check-record`): the trial evaluates each spared
        candidate too and reports each one that differs ("RECORD MISS").
        The gates run with it.

      The limits (the record does not see them; the check guards them in
      the gates): a callback that C code calls through a `@cfunction`
      pointer; a value that the expansion of a macro of a changed method
      writes into the program; the line of a method that a form reads by
      reflection.

      The parts, fixed before the work:
      - [x] U1. The Julia change and its test in the Julia tree; the build
            of Julia.
            Done 2026-11-25: Julia `d7634dd080` on `pr-linked-products` (93
            lines in `src/`, 120 lines of its test `test/use_record.jl`; not
            pushed; the commit was amended four times, for the points
            below). Facts:
            - The function is `jl_set_use_record(holder)`. The holder is a
              `Vector{Any}` whose first element is the storage of an
              `IdDict`; its owner keeps it alive.
            - The places of the test: the end of the slow path of the lookup
              of a call (`jl_lookup_generic_slow`), `invoke`
              (`jl_gf_invoke_by_method`), a compiled top-level thunk
              (`jl_invoke_oneshot`), a read of a global by the interpreter
              (2 places), `getglobal`, `jl_boundp` (both `isdefined`
              builtins), `jl_module_names`, and the queries of the method
              table (`jl_matching_methods`, `jl_gf_invoke_lookup`,
              `jl_gf_invoke_lookup_worlds`, `jl_method_lookup_by_tt`,
              `applicable`). The first version had the test in
              `_gf_invoke_lookup`, which the dispatch of a call uses too:
              each call that missed the method cache recorded the type of
              its function, and a record got too wide.
            - One more place came with the second amendment: the slow path
              of a call of a method instance with no compiled code
              (`_jl_invoke_compile`) records the instance whose code runs.
            - The third amendment: a query of the methods of a function
              records its tuple type, not only the type of the function, so
              that a keyword query names the function of the call.
            - The fourth amendment: while a holder is set, a call site of
              the interpreter keeps what it holds and makes no new cache
              object (found by the memory of the results process on
              projectured).
            - The fast path of a dynamic call has no new instruction. A set
              of a holder empties the call-site cache, and a call site of
              the interpreter passes its own cache by while a holder is set
              (one more test of a flag there).
            - The compiler removes a call with no effect whose value nothing
              reads (`isdefined`, `hasmethod`, `applicable`): such a call
              gives no record, and it needs none.
            - Only the runtime library changed: `make -C src` takes 1 m 36 s
              (2 cores), and the system image and the compiled package files
              stay valid.
            - The test sets of Julia near the change pass: `use_record`,
              `interpreter`, `reflection`, `compile_apart`, `worlds` (932
              checks, before the amendments; the test `use_record` passed
              again after each one). With the final commit the five sets
              pass again: 936 checks.
      - [x] U2. The record in the results process: the windows around the
            evaluation of each candidate, the entries, the open forms, the
            file `record.txt` (`src/record.jl`).
            Done 2026-11-25 (CompilerServer.jl `28a8053`: `RcRecorder`,
            `rc_record_start!`, `rc_recorded_uses`, `rc_use_entries!`,
            `rc_record_report!`, `changes_results`). Facts:
            - The window of a form is the evaluation of its expansion and of
              its initializer (`rc_candidate_start`). The print of a result
              calls no method of the program, so it has no window.
            - The entry letters: `I` a method instance of the image, `M` a
              method (the instance was made by the process), `B` a binding,
              `N` a binding by module and name, `E` a module whose names
              code listed, `F` the type of a function whose methods a query
              read, `C` a type whose constructors a query read, `U` the
              shared entry of inference.
            - Julia names the type of a call of a type `T` in a dispatch
              tuple `TypeEgal{T}` (this Julia), not `Type{T}`: a query of the
              constructors of `T` came with that type.
            - A method, a closure type and a binding that the evaluation
              itself made are parts of the form: they get no entry.
            - The file has one line for each entry and one line for each
              form; an open form has the reason and a text of the object
              that opened it.
      - [x] U3. The trial spares a candidate by its record, and the check
            option reports a spared candidate that differs.
            Done 2026-11-25 (`28a8053`: `RcSparing`, `rc_trial_sparing`,
            `rc_touch_methods!`, `rc_touch_changed!`, `rc_is_spared!`; the
            option `--check-record`, `check_record` of `executable_build`).
            Facts:
            - The trial evaluates the changes in the load order, and the
              candidates between them. After each change it touches the
              entries: by the signature of each method that the change
              defined or replaced, and by what the program shows (code with
              an end, a binding with another partition, a module with
              another count of names). A candidate is judged at its place.
            - The method filter keeps a method of the same code in place of
              a new definition; such a method touches nothing.
            - A record that can not be read spares no candidate, and the
              build goes on.
      - [x] U4. The tests (a form that ran the changed function; a form
            that did not; a callee that compiled code holds; a new method
            that takes a call over; a reflection call; a name that a form
            asks for) and the two gates on the medium project with the
            three checks.
            Done 2026-11-25 (`28a8053`). Facts:
            - The 243 tests pass (7 new). The test of the record runs nine
              forms against functions of Base, which is a program of the
              image of a test process: a call of image code that calls
              `splitdir` with no dispatch, a dynamic call, a name that the
              module does not bind, the names of a module, `hasmethod`, a
              `->` of the form itself, a method that the image does not
              hold (the form is open), and a comprehension (the shared
              entry). Three edits follow: a new method that takes a call, a
              new name, and the method that image code calls with no
              dispatch (only the mark of Julia tells). The spared forms after
              each edit are the expected ones.
            - The gate of the file of changes passes on the medium project
              in four passes of 15 cases (a new case: the body of a macro):
              each candidate with the three checks; the rules; the rule of
              the record with its check; no results. No spared candidate
              differs. Each of the 325 forms with a result has a record, and
              none is open, the same in each run.
            - The pass that compares each candidate shows the record: a body
              edit of a function that no form runs spares 325 of 325; the
              body of a macro spares 322 (2 entries touched); a new function
              spares 73 (the shared entry: 252 forms hold it).
            - The gate of the command passes its 14 builds on the small
              project with the three checks; each first image and each whole
              image has its record.
            - Found on the way (three runs of the gate): a form with a
              comprehension was open for inference (201 of 325); the query
              of a constructor has the type `TypeEgal{T}`; and the count of
              open forms changed from run to run (3 to 9), because the
              record did not hold the instance whose code runs. The design
              points above hold the corrections.
      - [x] U5. The measure on projectured: the count of open forms by
            reason, the size of the file, the time of the results process,
            and the five calls of K5 (one with the three checks).
            Decided before the measure: when more than 5 % of the forms of
            projectured are open because they ran code that the results
            process compiled, part U2 gets a walk over the static edges of
            that code; else that walk is not built.
            The first measure, 2026-11-25 21:52 to 22:21 (CompilerServer.jl
            `28a8053`, the record with no walk; a job of 6 cores with a cap
            of 30 GB; wall times; the first build had the store of two
            builds that failed):

            | what | with the record | before (K5) |
            |---|---|---|
            | the first build | 1,673.9 s: the normal build 776.9 s, the loaded process 856.2 s, the link 12.5 s, the results process 27.4 s | 2,679.3 s (no store) |
            | the results process | 26.8 s, of which the evaluations 24.4 s | 13.1 s, 11.5 s |
            | the record | 2,565 forms; 1,816 with entries and 749 open; 16,282 entries (B 13,697, I 1,765, N 408, M 227, E 139, F 41, C 4, U 1); a form has 71 to 6,610 entries, 111 in the median; the file has 2.3 MB | |
            | a small edit (a new body of `set_clock_time!`) | 13.5 s: the process of the changes 12.4 s (the apply 10.2 s, of which the trial 7.8 s: first half 0.9 s, second half 6.4 s) | 17.9 s (the trial 12.4 s, second half 11.0 s) |
            | the candidates of that trial | 2,468 active, 1,720 spared, 748 evaluated; the rule takes 0.3 s | 2,468 evaluated |
            | the largest process of that command | 2.0 GB | 2.7 GB |
            | the same edit with the checks of the stored results and of the record | 30.5 s; 0 "STORED MISS", 0 "RECORD MISS" | 29.5 s |

            Facts:
            - The 749 open forms are open for one object, the method
              instance `IOContext(::IOBuffer, ::IOStream)`, compiled when the
              process started. By the rule above (29 % is more than 5 %) the
              walk over the edges of such code is built (`c0657db`).
            - A replay of the edit by hand in a process from the image
              touched the query entry of `Core.kwcall`, the one function of
              each call with keywords; the record now names the function of
              the call.
            - A first build of projectured needs a job cap of 29 GB or more:
              with 25 GB and with 26 GB (also with 3 image threads) the
              kernel stopped the fork that writes the image, after 45 and 31
              minutes. With 29, 30 and 34 GB it passes.
            - The measure with the walk waits for free memory (other
              sessions hold 44 of the 48 GB of the job caps).

            The second measure, 2026-11-26 00:20 to 00:45 (CompilerServer.jl
            `c0657db`, Julia `d7634dd080`). It has no new first build: no
            29 GB were free (a session job of another session held 25 GB
            with a bound of 12 hours). Each process started from the first
            image of the first measure and loaded `src/record.jl` of now
            into it before its work (the scripts `pu_hybrid_pre.jl` and
            `pu_hybrid.sh` of the session); the process of the changes ran by
            hand, as the command starts it, and wrote no file. The counts are
            those of the code of now; the times are near those of a build
            with it, and they are not from one. One thread, wall times:

            | what | corrected record | first measure | before the record |
            |---|---|---|---|
            | the results process | 22.3 s (the evaluations 20.4 s), 2.6 GB resident | 26.8 s | 14.3 s, 2.5 GB |
            | open forms of 2,565 | 0 | 749 | |
            | the record | 16,816 entries (B 13,789; I 2,117; N 411; M 307; E 139; F 47; C 4; K 1; U 1), 555,650 uses, 3.3 MB | 16,282 entries, 2.3 MB | |
            | a new body of `set_clock_time!`: the process of the changes | 6.3 to 7.0 s (the apply 4.5 to 4.7 s; the trial 2.0 s: first half 0.9 s, second half 0.5 s) | 12.4 s | 16.8 s |
            | the candidates of that trial | 2,467 of 2,468 spared; 1 entry touched (the names of `ClockModule`, in 1 candidate) | 1,720 spared | 0 |
            | a new body of `_is_method_signature` (1,187 forms hold its entry): the process of the changes | 15.6 s (the apply 14.0 s; the trial second half 10.0 s) | | |
            | the candidates of that trial | 1,260 of 2,469 spared, 1,209 evaluated, 0 differ; 11 entries touched | | |
            | each of the two edits with the checks of the stored results and of the record | 32 to 33 s; 0 "STORED MISS", 0 "RECORD MISS" | 30.5 s | 29.5 s |

            Facts:
            - With the walk and the keyword entries, no form of projectured
              is open, and the results are those of the first build.
            - The rule takes 0.5 s for one evaluated change.
            - An edit of a function that no form uses leaves 1 candidate to
              evaluate; the trial of such an edit goes from 12.4 s (step SS)
              to 2.0 s. The process of the changes goes from 16.8 s to 6.3
              to 7.0 s. What is left there: the apply with no trial (2.7 s:
              the read of the 924 files 1.3 s, the scan of the method
              instances), the first half of the trial (0.9 s: the run of the
              statements), the compile of the changed code ("again", 0.5 to
              0.9 s), and the start of the process.
            - An edit of a function of the macros evaluates each form that
              uses it: that is the work that the edit needs.
            - One more fault showed: while a record was on, a call site of
              the interpreter made a new cache object at each call, and a
              copy of a process collects no garbage. The results process
              took 11.2 GB and 28 s. Corrected in the Julia change (its
              fourth amendment, `d7634dd080`): 2.6 GB and 22 s.

            The third measure, 2026-11-26 01:37 to 02:06, by the command
            (CompilerServer.jl `39ea8cf`, Julia `d7634dd080`; a job of 6
            cores with a cap of 29 GB, 6 image threads; wall times; the
            first build had the store of the first measure):

            | what | third measure | first measure | before the record (K5) |
            |---|---|---|---|
            | the first build | 1,677.5 s: the normal build 758.6 s, the loaded process 883.3 s (the load 62.8 s, the prepare 758.4 s, the save 58.5 s), the link 12.4 s, the results process 22.0 s | 1,673.9 s | 2,679.3 s (no store) |
            | the memory of the first build | the largest process 15.5 GB resident; the job reached its cap of 29.0 GB | | |
            | the results process | 21.4 s, of which the evaluations 19.4 s | 26.8 s | 13.1 s |
            | the record | 2,565 forms, 0 open; 16,323 entries (B 13,707; I 1,791; N 408; M 232; E 139; F 40; C 4; K 1; U 1), 552,669 uses; a form has 71 to 6,610 entries, 121 in the median; the file has 3.2 MB | 749 open | |
            | a new body of `set_clock_time!`, the command | 6.8 s: the process of the changes 5.7 s (the apply 4.0 s; the trial 1.6 s: first half 0.8 s, second half 0.35 s; the compile of the changed code 0.4 s) | 13.5 s | 17.9 s |
            | the candidates of that trial | 2,467 of 2,468 spared; 1 entry touched (the names of `ClockModule`, in 1 candidate); the rule takes 0.3 s | 1,720 spared | 0 |
            | the largest process of that command | 1.2 GB | 2.0 GB | 2.7 GB |
            | the same edit with the checks of the stored results and of the record | 31.5 s; 0 "STORED MISS", 0 "RECORD MISS"; the largest process 4.1 GB | 30.5 s | 29.5 s |
            | a run of the executable after the edit | exit code 0, 0.9 s | | |

            Facts:
            - The command gives the numbers of the second measure: 0 open
              forms, and 1 candidate to evaluate for an edit of a function
              that no form uses.
            - The record of the methods that the most forms use: the entry
              of `_is_method_signature(::Expr)` is in 1,187 forms, the one
              of `build_cell_struct_field_type` in 1,121, and each function
              of the `@document` macro in about 660.

            The second part of the third measure, 2026-11-26 02:10 to 02:27,
            by the command (the same job shape; each call starts from the
            state that the call before it left):

            | sources | way | time | memory (largest resident size of one process) | before the record (K5) |
            |---|---|---|---|---|
            | a new body of `_is_method_signature` (the macros of the cell structs call it) | changes | 15.9 s: the process of the changes 14.9 s (the apply 13.3 s; the trial 11.0 s: first half 0.8 s, second half 9.5 s) | 2.9 GB | |
            | the same sources, with the checks of the stored results and of the record | changes | 32.7 s; 0 "STORED MISS", 0 "RECORD MISS" | 4.7 GB | |
            | a new global variable and a function that reads it | whole | 929.0 s: the process of the changes 18.7 s, the loaded process 875.4 s (the load 60.6 s, the prepare 753.8 s, the save 58.0 s), the link 12.6 s, the results process 21.2 s | 16.1 GB | 910.5 s |
            | a new body of `set_clock_time!` again | changes | 6.6 s: the process of the changes 5.5 s (the apply 3.9 s; the trial 1.7 s: second half 0.36 s) | 1.2 GB | 18.1 s |

            Facts:
            - The edit of `_is_method_signature`: 1,260 of 2,469 candidates
              spared, 1,209 evaluated, 0 differ. 12 entries touched: the two
              instances of the function (in 1,187 and 660 candidates), two
              instances of a generator and two keyword methods whose code of
              the image ended (660, 660, 651 and 534 candidates),
              `set_cell_struct_source!` (40), and the entry of type inference
              (16). The rule takes 0.45 s.
            - The numbers of the command agree with those of the second
              measure (15.6 s, 1,209 evaluated).
            - For the edit that needs the whole image, the rule ends at the
              new global variable ("which is no definition of a method"),
              the trial spares none, and the process answers "whole image"
              with the reason of the change. The record of the whole image
              has 2,565 forms and 0 open, and its results process takes 20.7
              s.
            - After the whole image the small edit gives a file of changes
              again: 2,467 of 2,468 candidates spared.
            - After each call the executable starts and answers a wrong
              option in 0.8 to 1.0 s, with exit code 0.
            - Both jobs reached the cap of 29.0 GB at the write of the
              image, with no kill.
      - [x] U6. The documents and the numbers (`docs/julia-changes.md`,
            `docs/architecture.md`, `STATUS.md`).
            Done 2026-11-26 (CompilerServer.jl `a168b21`, `39ea8cf`): the
            block "The trial spares a form by the record of what it used" of
            `docs/architecture.md` with both measures, change 26 in
            `docs/julia-changes.md`, and section 3h of `STATUS.md`.


- [x] **SN. A file of changes carries `export`, `using` and `import`** (the
      owner, 2026-11-26, on "Do I work next on the edit that needs the whole
      image (929 s)? My recommendation is yes, and the first step is a design
      with questions to you, not code.": "Yes"; and on "Which target do you
      want for an `export`, `using` or `import` edit: seconds, as for a
      function body (way 1), or about 100 s for each kind of edit (way 2)? My
      recommendation is way 1 first [...] Way 2 comes after it, for the kinds
      that are left.": "Agreed"). The parts below, proposed 2026-11-26, are
      approved: the owner, 2026-11-26, on "Do I build step SN as proposed?":
      "Agreed".

      The facts of before the design:
      - The edits that go to the whole image today (929 s on projectured):
        `export`, `using`, `import`, a new module, a global variable, a
        top-level statement with a state, and an edit that the apply
        refuses. The measured case of the steps SE to SU is a global
        variable.
      - A count over the last 400 commits of projectured that change a Julia
        file under `source/` (by the text lines of each commit, so it is
        rough; a person builds many times for one commit):

        | form of the edit | commits |
        |---|---|
        | a line of `export`, `using`, `import` or `module`, in all | 140 (35 %) |
        | a name comes into an `export` line | 84 |
        | a name comes into a `using M: name` or `import M: name` line | 58 |
        | a name leaves an `export` line | 38 |
        | a `using M` line of a whole module comes | 25 (32 lines) |
        | a name leaves a `using M: name` or `import` line | 17 |
        | a `module` line | 3 |
        | a `using M` line of a whole module leaves | 0 |
        | a global variable | 0 |

      - The apply handles these edits (the id C3 of its catalog), in the
        loaded process and in the process of the changes. It refuses three
        forms: a `using` of a whole module that leaves (stock Julia can not
        take it back), a name that leaves while a used module exports the
        same name, and an import of a name that the module binds already.
      - The file and its install hold a name with a new meaning of the kinds
        constant, `using M: name` and `import` (the list `NAMES`, with the
        visibility of the name), and a name or an export that left (the list
        `REMOVALS`). Only `changes_carries` sends each C3 change to the whole
        image.
      - The probe of 2026-11-26 (a scratch worktree of the package at
        `16f0807` in which `changes_carries` takes C3; the changes gate on
        the small test project with the three checks; the patch and the log
        are in the scratchpad of the session, `cs/ex_probe.patch` and
        `cs/results/ex-probe.log`; the worktree is removed):

        | edit | the file | the executable | the names of the program against a session from the sources |
        |---|---|---|---|
        | a new exported function in the low package, a `using GenLow: name` and a call in the package above | written, 1.29 s | the output of its sources; compiles nothing at the run | equal |
        | the same with a `using GenLow` of the whole module | written, 0.95 s | the same | DIFFER: the module of the program does not use `GenLow` |
        | a new function, an `import GenLow: name`, a new method by the short name, and calls | written, 0.97 s | the same | equal |
        | an `export` of a function of the image | written, 0.57 s | the same | equal |

        So one part of the file is missing: the used modules of a module.
        The code of the file is right in that case too, because the file
        holds the name with its meaning.
      - In each of the four cases the trial compared each candidate ("reach:
        each candidate, because part3.jl:108 export is no definition and no
        plain statement"), and the rule of the record did not run: it holds
        only for a definition of a method or of a macro, and not with a
        reach of each candidate. On projectured that is the trial of before
        the record: a small edit took 17.9 s then, and 6.8 s with the record.
      - The probe did not run: a name that leaves an `export` line or an
        import, `public`, `import M` of a whole module, and a name with `as`.

      The design (mine; approved with the step):
      - The used modules of a module are data of the file, as the names are:
        a list of the entries that the image does not hold, each with its
        module, the used module and its flags. The install adds them before
        it gives the names their meaning, and it gives the partitions that
        Julia computes again for them the world of the images, as it does
        for a name.
      - The trial keeps both rules for an `export` and for a `using` or
        `import` line, and for a name that leaves by such a line. What such
        an evaluation writes into the program is the meaning of names:
        Julia ends the partition of each binding whose meaning changes
        (`jl_module_using`, `jl_module_public`), and the record of a form
        holds each binding that its evaluation looked up, also a name that
        its module did not bind. One touch rule is new: the entry of the
        names of a module (`E`) is touched when the exports or the used
        modules of that module change. The check of the record guards the
        rule in the gates.
      - What stays on the whole image: the three forms that the apply
        refuses, a `using` or `import` of a package that the image does not
        hold (its project file changes, so it is a first build), a new
        module, a global variable, and a statement with a state. They are
        the work of way 2.
      - No change of Julia is expected. If the install of a used module
        needs one, I stop and ask (PD7).

      Its parts, fixed before the work:
      - [x] N1. The file carries the changes of the id C3: `changes_carries`,
            the list of the used modules in the selection, in the file and
            in the install.
            Done 2026-11-26 (CompilerServer.jl `38a5508`). Facts and
            decisions of the work (mine):
            - The file has three new lists, not one. `USINGS`: the used
              modules of a module that the image does not list. `SHOWN`:
              each name that its module shows in another way (`:export`,
              `:public`, `:none`). `SETTLED`: each name that the code of
              the file reads through a used module.
            - The process finds the first two by a compare of a look at
              the modules of the program before the apply with a look
              after it (`changes_look`, `ChangesLook`). Julia keeps the
              export of a name in its binding partition and the public
              mark in a flag of the binding, so a look at the partitions
              does not find a `public` line of a name of the image.
            - Why `SETTLED`: Julia computes the meaning of a name that a
              module takes through a used module when code first asks for
              it, and gives it the world of the newest `using` of the
              module as its first world. In the program that is the world
              of the install, and the stock check then refuses the code of
              the file that reads the name (`binding_access_range`). The
              install asks for each such name after its other work, and
              gives the partition the world of the images, as it does for a
              name with a new meaning. The names come from the sources of
              the methods of the file and from the binding edges of its
              code instances (`changes_settled`).
            - A fault of before the step shows by the same case, and the
              list corrects it: a new value of an exported constant that
              another module reads through its used module gave code of
              the file that the program did not accept. With the list left
              out, the unit case "exported constant" fails, and only that
              one of the seven.
            - A `using` that gives its names on comes only from the macro
              `Base.Experimental.@reexport`, a statement of another kind,
              which a file does not carry: so the list holds no flag.
            - The gate on the small test project, with the three checks:
              the four cases of the probe, a body edit and the value of a
              constant give a file in 0.58 to 1.03 s, the output of their
              sources, no function compiled at the run, and the names of a
              session from the sources. The tests of the package: 253 pass
              (7 new cases of the small package).
      - [x] N2. The trial: the rule of the reach does not take each
            candidate for an `export`, `using` or `import` line, and the
            rule of the record holds for them, with the new touch rule.
            Done 2026-11-26 (CompilerServer.jl `fa7227d`). Facts and
            decisions of the work (mine):
            - The rule of the reach: such a line touches the names of the
              line, and for a `using` of a whole module the names that the
              module shows now (`rc_reach_line_names`). When the program
              does not hold that module, each candidate is reached.
            - The rule of the record holds for the item kinds `:export` and
              `:using`, and for a name that leaves in the ways `:exported`,
              `:imported` and `:replaced`.
            - An entry of a binding is touched when the meaning of the name
              has an end, not when its partition has one: the partition of
              now has another kind or another value (`rc_meaning_ended`).
              Julia makes a new partition for an export that comes or
              leaves, so the first form of the rule touched each form that
              read a name whose export changes.
            - The entry of the names of a module is touched by a print of
              what a list of its names shows (`rc_names_print`): the count
              of its names, each shown name, and the count of its used
              modules. This is the "new touch rule" of the design, by a
              look at the program and not by the module of the changed
              line.
            - One rule is new against the design: such a change touches the
              shared entry of type inference (`U`). Inference reads the
              meaning of a name with no entry. On projectured 16 forms hold
              that entry; on the medium test project 252 of 325.
            - Small test project: with the rules alone, each of the four
              cases compares 1 candidate of 97 (before: 65, each one that
              is active).
      - [x] N3. The tests and the gates. The gate of the file of changes
            compares the exports, the used modules and the imports of each
            module of the program with those of a session from the sources,
            and it gets the four edit cases of the probe; a file of changes
            is the expected answer for them. The forms that need an export
            or an import in the first image (a name that leaves, `public`,
            `as`) are cases of the test of the small package
            (`test/packages/ChangesApp`), so the generated project and the
            numbers of the harness stay. The gate of the command expects a
            file of changes for its `export` edit, and it keeps the new
            global variable for the whole image.
            Done 2026-11-26 (CompilerServer.jl `38a5508`, `1c14e33`):
            - The tests of the package: 253 pass. The seven new cases of
              the small package: a used module that comes, an export and a
              public name that come, an export and an import that leave, an
              import with another name, and a new value of an exported
              constant that another module reads through its used module.
            - The gate of the file of changes, 20 cases: on the small test
              project (97 candidates) and on the medium one (433
              candidates, 325 with a record), each in one pass with the
              three checks and one pass with the rules alone. No candidate
              that a rule left out differs. On the medium project a name
              case takes 0.76 to 1.69 s from the start of the process to
              the linked file, with the rules alone.
            - The gate of the command, 15 builds: an `export` takes the way
              of a file of changes in 1.4 s (the whole image before: 64.6
              to 65.6 s), and a `using` of a module on top of it takes 1.7
              s; the program shows the export and uses the module.
      - [x] N4. The measure on projectured, by the command, with the checks
            in one more call of each edit: a new exported function with a
            `using ..Module: name` and a call in another module; a `using
            ..Module` line of a whole module that comes with a call of an
            exported name; a name that leaves an `export` line. Expected
            (my estimate): 7 to 9 s each, against 929 s.
            The first run, 2026-11-26 11:19 to 12:36 (CompilerServer.jl
            `fa7227d`; a job of 6 cores with a cap of 29 GB; the machine
            had a load average of 4 to 42 from other work; wall times):

            | call | way | time |
            |---|---|---|
            | no first build | first | 3,101.8 s: the normal build 1,846.3 s (no store), the loaded process 1,219.8 s (the prepare 1,098.1 s), the link 12.3 s, the results process 22.2 s |
            | a new body of `set_clock_time!` | changes | 7.8 s; 2,467 of 2,468 candidates spared |
            | a new exported function of `ClockModule`, a `using ..ClockModule: name` in `DeviceModule`, and a call there | whole | 1,289.8 s; "a change that a file of changes does not carry: D2 KernelModule.jl:15 other, D2 ProjecturedKernel.jl:56 other" |

            Facts:
            - projectured exports the names of its modules by statements:
              `KernelModule` uses each module of the kernel and exports
              each name that one exports, by a loop
              (`Core.eval(@__MODULE__, Expr(:export, ...names(_m)...))`),
              and the package module exports each name of `KernelModule`
              by a second loop. 47 files of projectured hold such a
              statement (each package, the platform, the umbrella
              packages). The generated test project has none.
            - A new export changes the result of those statements (the
              trial prints the names that the module of a statement
              shows): 2 candidates differ, the apply evaluates them again
              (D2), and a file does not carry a statement that gives
              another result. So a new export of projectured takes the
              whole image, as before the step. The program is right: it
              shows the name, and the new function gives its value.
            - An export that LEAVES gave a fault that the step made
              possible. The evaluation of such a statement again takes no
              export back, so its prints of now are those of before, and
              the trial sees no difference. The file then takes the name
              out of the export line of its module, and the modules of
              the statements keep it: the program differs from a load of
              the edited sources. Before the step, each export change went
              to the whole image, which is right. The apply of a loaded
              process has the same fault for such a statement, also before
              the step.
            - The safe rule (mine, 2026-11-26): when a name leaves an
              export line, the trial refuses the edit at the first
              statement that can export it again: a statement whose record
              holds a touched entry of the names of a module, and each
              statement when no record tells. The command then writes the
              whole image. Two new cases of the gate of the edit cases
              hold it: `reexport_statement_name_left` (must be refused)
              and `reexport_statement_name_came` (applied; the program
              equals the load of its sources). The gate has 57 cases:
              44 applied, 13 refused, no fault.
            - The calls of the other two edits of this run are not valid:
              after the whole image, the base of the build was the
              sources of the first edit, so each one also removed the new
              function of that edit, and the load average was 40.

            The second run, 2026-11-26 13:12 to 15:52 (CompilerServer.jl
            `8da3829`, with the safe rule; the same job shape; the load
            average of the machine was 22 to 67 from other work, so each
            time is high; wall times of the command):

            | call | way | time |
            |---|---|---|
            | the first build, with the store | first | 3,390.4 s (load average 34 to 66) |
            | a name that leaves the export line of `ClockModule`, and its reader names the module | whole | 2,031.0 s; "the apply refused the edit: C3 KernelModule.jl:15 other: a name leaves an export line, and this statement lists the names of a module" |
            | on the base of that whole image (load average 22 to 38): a new body of `set_clock_time!` | changes | 10.2 s; 1 of 2,468 candidates evaluated |
            | a `using ..ClockModule` of the whole module in `DeviceModule`, and a new function that calls an exported name | changes | 10.7 s; 15 of 2,468 candidates evaluated; the program uses the module, and the call gives its value |
            | the same sources, with the checks of the stored results and of the record | changes | 43.7 s; no miss |
            | a `using ..ClockModule: get_clock_time`, and a new function that calls it | changes | 12.4 s; the program was WRONG at this commit: the name was not in the module |
            | an `import ..ClockModule: get_clock_time`, a new method by that name, and a call | changes | 12.6 s; the program gives the values; with the checks 63.0 s and no miss |

            Facts:
            - A `using` or `import` edit of projectured takes the way of a
              file of changes, 0.5 to 2.4 s more than a body edit in the
              same run. On a calmer machine a body edit takes 6.8 to 7.8 s.
            - The refusal by the record works on projectured: the trial
              stopped at the statement of `KernelModule`, whose record
              holds the touched entry of the names of `ClockModule`. After
              the whole image, the three modules do not export the name.
            - Two faults of the file showed in this run, and no gate saw
              them, because each gate case ran the name only in code of
              the file, where the name is resolved at the build. Corrected
              in `2147351`: (1) a name of a `using` line with names was not
              in the file: no list of the names of a module holds such a
              name without each exported name of each used module, so the
              apply tells the session each `using` and `import` line that
              it evaluates (`changes_record_imports!`). (2) A new method
              that reads a name through a new used module, with no code in
              the file, failed the stock check of a new method
              (`scan_new_method!`): the settled names now hold each name of
              the sources of the methods of the file, also one that no code
              asked for. The tests of the small package have three cases
              with a function that the program compiles (256 pass), the
              gate of the file of changes has one more case (21) and calls
              such a function of each name case in the program.
            - The first calls of this run listed 7 changes for an edit of
              one line. The cause is outside the package: the application
              of the measure tracks three packages outside its worktree
              (`ModelContextProtocol.jl`, `ClaudeCodeACP.jl`,
              `AgentClientProtocol.jl`, 41 files), and another session
              changed two files of one of them at 13:38, during the first
              build. A measure must copy such a package first.
            - The record of the statements of projectured that list names:
              77 of the 2,565 forms hold an entry of the names of a
              module. The statement of `KernelModule` holds 25 such
              entries, 858 bindings, 96 method instances and 7 methods,
              and none of these methods is a method of the project: the
              statement ran only code of Julia.

            The third run, 2026-11-26 18:35 to 19:29 (CompilerServer.jl
            `2147351`, the final code of the step; the application of the
            measure has copies of the three packages outside its worktree;
            a load average of 9 to 27 at the first build and of 10 to 22
            at the edits; each edit starts from the sources of the first
            build; wall times of the command):

            | call | way | time |
            |---|---|---|
            | the first build (the manifest of the application changed, so the normal build ran again) | first | 3,085.5 s: the normal build 2,130.5 s, the loaded process 910.4 s (the prepare 780.8 s), the link 15.2 s, the results process 28.5 s |
            | a new body of `set_clock_time!`, two calls | changes | 9.3 s and 7.3 s; 1 of 2,468 candidates evaluated |
            | a `using ..ClockModule` of the whole module, and a new function that calls an exported name | changes | 9.0 s; 15 candidates evaluated; with the checks 43.0 s, no miss |
            | a `using ..ClockModule: get_clock_time`, and a new function that calls it | changes | 8.2 s; with the checks 34.7 s, no miss |
            | an `import ..ClockModule: get_clock_time`, a new method by that name, and a call | changes | 7.6 s; with the checks 33.6 s, no miss |

            Facts:
            - Each call lists only the changes of its edit (1, 2 and 3), and
              no candidate moves or differs.
            - For each of the three edits, a process with the image and the
              file gives the value of the new function, which the program
              compiles at that call. So the two corrections of `2147351`
              hold on projectured.
            - A `using` or `import` edit takes as long as a body edit of
              the same run.

            What the step did not reach: an `export` edit of projectured in
            seconds. The cause is the statements that export the names that
            they list.

            The decision of the owner, 2026-11-26. I asked how to handle
            those statements, with three options: A, leave them on the
            whole image and make the whole image faster next; B, a rule
            with no change of Julia (a statement whose record holds no
            method of the project changes only names, and the file carries
            it); C, B with a change of Julia that records each export of an
            evaluation. I recommended B. The owner: "is the general rule in
            B some magic machinery of code evaluation?". My answer: it
            needs no new machinery to run code, but it is a guess from the
            record of one run, and it is wrong for a statement that also
            changes a value with a function of Julia (`push!` in the loop);
            a wrong program with no message is worse than a slow build; I
            changed my recommendation to A. On "Do you agree with A: leave
            these statements on the slow way, and make the whole image
            faster next?" the owner: "yes, I agree with A".
            - So no rule guesses what a statement changes. An `export` edit
              of a project with such statements takes the whole image.
            - A declared form exists in Julia 1.15-DEV:
              `Base.Experimental.@reexport using M` (a `using` with a flag;
              Julia keeps the exports of the module current). It is marked
              experimental, and Julia 1.13 does not have it. It is no part
              of this step.
            - The next work is the whole image (way 2 of the question of
              2026-11-26), with a design by questions first.

            Facts for that design: a probe of 2026-11-26 (a scratch worktree
            of the package at `0d7a414`, removed; the patch, the two scripts
            and the log are in the scratchpad of the session:
            `cs/wp_probe.patch`, `cs/whole_probe.jl`, `cs/whole_probe_run.jl`,
            `cs/results/wp-probe-3.log`). The small test project, 6 cores, a
            machine with a load average of 24 to 34; wall times.
            - The idea: the first image keeps what its writer knew (the
              pairs of code instance and source of the driver, and the
              parts of the session of the provider). A process that starts
              from the first image, in the output mode of an image build,
              applies the sources of now, compiles again what is invalid,
              prepares (`image_prepare!`), and its fork writes the image.
            - First form: 73 to 82 s for the process, no gain. Only 17,006
              of 74,208 pairs stayed, and the driver inferred 61,918
              functions again. Cause: the name of a part holds the build id
              of the system image of the process (`apart_settings`,
              `system_image = Base.module_build_id(Base)`), and the first
              image is a new system image: 0 of 36,811 parts of the session
              had their name in the new process.
            - Second form: the first image also keeps the build id of the
              system image that its parts were made with, and a process
              from the first image names its parts with it. Then each of
              the 36,813 parts has its name, 74,186 to 74,213 pairs stay,
              and:

              | edit | the process | of that: the prepare | the save | the link | the image |
              |---|---|---|---|---|---|
              | no edit | 16.3 s | 5.2 s | 10.3 s | 6.5 s | 283.8 MB |
              | the body of a leaf function | 20.3 s | 5.5 s | 13.6 s | 6.3 s | 285.6 MB |
              | a new global variable | 18.4 s | 4.5 s | 12.9 s | 6.5 s | 285.5 MB |
              | a new exported function, and a using of its module | 19.5 s | 5.7 s | 12.5 s | 6.5 s | 285.7 MB |

              For each one the linked image gives the output of its
              sources and compiles no function of the project at the run;
              the new global variable has its value. The whole image of
              today takes 64.6 to 65.6 s on a calmer machine (the loaded
              process 59.8 to 60.7 s, the link 3.8 s); in this run the
              first prepare of a loaded process alone took 62 to 112 s.
            - The process has 650 to 700 MiB resident at the end of its
              prepare (4.0 to 4.9 GiB when it inferred again).
            - The first image with the kept state has 282.9 MB; the first
              image of the gates has 248.7 MB (the same project, no kept
              state): 34 MB more, 14 %.
            - Each prepare of a process from the image finds about 4,600
              "new functions" also with no edit (not looked at: the code of
              the process itself, or of the world of the compiler).
            - A fault to look at: in a process from the first image the
              kept hash of the settings (`APART_SETTINGS_HASH[]`) is 0, not
              `nothing` and not the hash of the loaded process, so
              `apart_settings_hash` answers 0. The probe sets it to
              `nothing` at the start of each prepare.
            - What this way does not cover: an edit that the apply refuses
              (an export that leaves with a statement that can export the
              name again; the 12 other refused cases of the gate). The
              process from the image can not apply it, so the image comes
              from a load of the sources, as today.
            - Each whole image of this way holds what its process held:
              also the methods that an edit replaced. The image grows with
              each one (1.7 to 1.9 MB here), until a first build.

            The first decision of the owner for that design, 2026-11-26. I
            asked where the table of the writer is saved: inside the image
            file of the executable (the probe; 34 MB more on the small test
            project), or in a file of its own beside it. The owner:
            "Separate file is better because it's not loaded when the binary
            is simply used".
            - So the image of the executable holds no data that only a
              build uses.
            - What the table holds, by the code (`apart_choose_parts`): a
              function of the stock system image gets no part, so the image
              writer compiles it from its source; each other function has a
              part in the store, under a name that a process computes from
              the function (`apart_part_name`). So the rows of the table
              with a part can be made again from the image and the store,
              and only the rows with a source hold what is nowhere on disk.

            A second probe for that decision, 2026-11-26 (a scratch worktree
            of the package at `8ff086d`, removed; `cs/wp_probe2.patch`,
            `cs/whole_probe2.jl`, `cs/whole_probe_run.jl`,
            `cs/results/wp-probe2.log` in the scratchpad of the session).
            The small test project, 6 cores, a quiet machine (load average
            3); wall times.
            - The form: the image holds nothing of its writer, and no new
              file exists. A process from the first image reads the
              manifest of the product in the store: the build id of the
              system image that the parts were made with (the settings of
              the manifest hold it already), and the names of the parts.
              It walks the code instances of the image that have machine
              code (43,706), and each one whose part name is in the
              manifest is a pair with no source (36,364 of the latest
              world, 34,368 of the world of the compiler; 0.25 s). Then the
              apply, the compile of the invalid code, the prepare and the
              save, as in the first probe.
            - The provider has no session, so it reads and checks the
              record of each part (38,800 parts held; 42 to 65 do not hold
              by the check of the code in depth, and the writer infers
              those again). The functions of the stock system image get
              their sources again in under 1 s (17,103 to 18,849 "sources
              restored").

              | edit | the process | of that: the prepare | of the prepare: the read and the check of the parts | the save | the link | the image |
              |---|---|---|---|---|---|---|
              | no edit | 15.5 s | 9.1 s | 7.2 s | 5.7 s | 3.8 s | 247.8 MB |
              | the body of a leaf function | 16.7 s | 8.6 s | 6.6 s | 7.3 s | 3.8 s | 249.7 MB |
              | a new global variable | 14.9 s | 8.3 s | 6.4 s | 5.8 s | 3.8 s | 249.7 MB |
              | a new exported function, and a using of its module | 16.8 s | 8.5 s | 6.6 s | 7.4 s | 3.8 s | 249.7 MB |

              In the same run the whole image of today takes 69.4 s (the
              loaded process 65.6 s: the load 2.2 s, the first prepare 48.5
              s, the save 11.0 s; the link 3.8 s). Each image of the probe
              gives the output of its sources and compiles no function of
              the project at the run; the new global variable has its
              value. The process has 880 to 960 MiB resident at the end of
              its prepare. The image does not grow: 247.8 to 249.7 MB
              against 248.7 MB of the first image.
            - Two changes of the package code were necessary in the probe,
              beside the new process: in a process from the first image,
              "a function of the stock system image" is a function of the
              image with no part in the store (each function of the first
              image has the flag of an image); and a pair with no source
              stays when the store holds its part.
            - The cost against the first probe is the read and the check of
              each part: 6.4 to 7.2 s for 38,800 parts. The product of
              projectured has 97,339 parts in its manifest: about 17 to 25
              s there, if the time follows the count (my estimate).
            - My estimate for projectured, not measured: the apply 5 to 19
              s, the prepare 25 to 30 s, the save 58 s, the link 13 s, the
              results process 21 s: 125 to 140 s, against 929 s.
      - [x] N5. The documents: `docs/architecture.md` (the table of the
            ways, the limits of the file), `STATUS.md`, and
            `docs/julia-changes.md` only if a change of Julia comes.
            Done 2026-11-26 (CompilerServer.jl `1c14e33`, `bdf22b6`,
            `2901b9f` and the commit of the numbers of projectured). No
            change of Julia came.

- [x] **SW. The whole image from the image of before** (the owner,
      2026-11-26, on "Do you agree with A: leave these statements on the slow
      way, and make the whole image faster next?": "yes, I agree with A"; on
      the place of what a build keeps for the next build: "Separate file is
      better because it's not loaded when the binary is simply used"; and on
      "Do I build the form with no file first, and add the table file later
      only if the measure on projectured shows that the 17 to 25 s matter?":
      "Yes"). The owner approved the build of this form before the parts
      below were written. The parts W1 to W5 and the decisions D1 to D9 are
      proposed by the assistant (2026-11-26).

      The target: an edit that a file of changes can not carry, and that the
      apply takes, gets its whole image from a process that starts from the
      image of before. Today a new process loads the sources and infers each
      function again: 929 s on projectured (the load 61 s, the prepare 754 s,
      the save 58 s, the link 13 s, the results 21 s). The second probe gave
      about 20 s against 69 s on the small test project. My estimate for
      projectured is 125 to 140 s, not measured.

      The design:
      - D1. The process reads only what is on disk already: the image of
        before, the store, and the manifest of the product in the store.
        The image holds nothing of its writer, and no new file exists.
        Rejected: the state of the writer in the image (the decision of the
        owner), and a table file beside the image (later, only if the
        measure of W4 shows that the check of the stored parts matters).
      - D2. The manifest gives two facts: the system image that the names of
        the parts were made with (the settings), and the names of the parts
        of the image. Both are hints. The record of each part is checked
        against the code of the process, as in each build. So a manifest
        that is not that of the image costs time, and it gives no wrong
        code.
      - D3. A function of the image with machine code whose part the
        manifest names is a pair with no source: the provider serves it when
        its record holds. Each other function gets its source from
        inference again, as in the loaded process. A pair with no source
        whose record does not hold gets no new part in this build: the
        writer infers and compiles it, and the next build makes its part.
      - D4. The process applies the edit as the process of the changes does,
        and it keeps no ledger. The program in its memory is then the
        program of the sources of now, by the promise of the apply. A file
        of changes rests on the same promise; the cases gate guards it.
      - D5. The copy of the sources for the next base folder is made before
        the apply. After the apply, the process compares each tracked file
        with its copy; a difference ends the process with a reason.
        Rejected: a copy after the apply (a source that changes between the
        read of the apply and the copy gives a base folder that is not the
        program).
      - D6. The workload and the statements run again in the process, after
        the code that the edit made invalid is compiled again: the image
        holds the code that they compile, as the whole image from the
        sources does. Rejected: no run (the image can miss code that only a
        run finds).
      - D7. The command never refuses. When the process of the changes
        answers that the apply refused the edit, the command loads the
        sources at once. When the process from the image fails for any
        reason, the command loads the sources then. The line of the report
        and the record of the builds name the form: from the image of
        before, or from the sources.
      - D8. No new option. `whole = true` takes the process from the image
        first. `first = true` makes each product again from the sources.
      - D9. The new base folder takes the place of the old one in an order
        that fails safe: the link of the image of before goes first, so a
        command that stops in the middle leaves a base folder with no
        image, and the next build loads the sources.

      Not in this plan: one process in place of two (the process of the
      changes writes the whole image itself); a table file beside the
      image; a limit for the methods that a chain of such images keeps
      after their replacement.

      The parts:
      - [x] W1. The image writer of a process that starts from an image of
            its product (`src/image.jl`, `src/apart.jl`, `src/provider.jl`):
            the settings name the system image of the manifest; the pairs
            come from the image and the manifest (D3); the provider makes
            no part from a pair with no source; the fork takes this state
            out of the image. Find why some parts do not hold when no
            source changed (42 on the small test project, the reason
            `:deep`), and repair it if it is a fault.
            Done 2026-11-27 (CompilerServer.jl `18ef2c8`). The reason is
            found and it is no fault of the check (the facts below); it has
            no repair in this step.
      - [x] W2. The process and the command (`src/executable.jl`): the entry
            of the process (the base folder is that of the image; the copy
            of the sources; the apply with the results and the record of
            the image; D5; compile again; the workload; the prepare; the
            save), the base folder of the new image (D9), the results
            process, the two fall-backs (D7), and the report.
            Done 2026-11-27 (CompilerServer.jl `557fea3`).
      - [x] W3. The gates. The gate of the command gets: a second whole
            image on top of the first one, a new module, a file of changes
            after each of them, the form of each whole image, and a
            compare of the digest of the program of each new image with a
            load of its sources. The unit tests, the changes gate, the
            cases gate and the two gates of the image writer pass.
            Done 2026-11-27 (CompilerServer.jl `1617873`). The gate of the
            command passes its 20 builds; 256 unit tests pass; the changes
            gate on the small test project passes with the three checks and
            with the rules alone; the cases gate passes (57 cases, 44
            applied, 13 refused, no fault); the gate of the image of a
            loaded process and the gate of a system image with parts pass.
      - [x] W4. The measure on projectured by the command: a first build,
            then a new global variable, a body edit after it with the two
            checks, a new export (the loop statements evaluate again), and
            a body edit after it. Each time by step, the resident memory of
            the process, the size of each image, a run of each executable.
            Done 2026-11-27, two times. The first measure found a fault and
            500 s in the selection; both are corrected (CompilerServer.jl
            `857d1cf`, `bb65b97`), and the second measure has the numbers of
            the corrected code (the facts below).
      - [x] W5. The documents: `docs/architecture.md` (the table of the
            ways, the process from the image, its limits), `STATUS.md`, and
            `docs/julia-changes.md` only if a change of Julia comes.
            Done 2026-11-27 (CompilerServer.jl `737702a`; no change of
            Julia).

      Facts found in the work (2026-11-26 and 27; the code of W1 to W3 in
      the worktree of the package):
      - The names in the code: `image_resume!` (the pairs from the image and
        the manifest), `APART_SYSTEM_IMAGE` (the system image that the
        settings name), `changes_next_base!` (the copy of the sources, the
        apply, the base folder of the next image), `executable_next_image!`
        and `executable_next_main` (the command and its process; the work
        folder `<app>.build/next-image`), the field `from_image` of the
        answer of the command.
      - The gate of the command on the small test project, first run with
        the whole chain (6 cores, a machine with the jobs of another
        session, wall time of the command in a process of its own):

        | edit | the image comes from | time | before this step |
        |---|---|---|---|
        | a new global variable | the image of before | 26.7 s: the process 21.1 s (prepare 13.6 s, save 6.6 s), the link 4.2 s | 64.6 to 65.6 s |
        | another value of it, on top of a file of changes | the image of before | 21.2 s: the process 15.9 s (prepare 8.9 s, save 6.0 s), the link 4.0 s | |
        | a new module, on top of it | the image of before | 20.8 s: the process 15.6 s (prepare 8.1 s, save 6.8 s), the link 4.0 s | |
        | a new signature of a C entry (the apply refuses it) | the sources | 71.6 s | 64.6 to 65.6 s |
        | a base folder with no state (both processes fail) | the sources | 68.2 s | 64.6 to 65.6 s |

        After each of the three images in a row, the executable gives the
        output of its sources, the digest of the program of the image (each
        method with its place and its code, each global) is that of a load
        of its sources, and the next small edit gives a file of changes in
        1.3 to 1.5 s. The process has about 0.9 GiB resident before the
        save. One more such image in a job with 1 core takes 23.8 s (peak of
        the job 3.5 GB). The first build of the gate needs a job cap above
        9 GB (peak 10.5 to 11.9 GB with 6 image threads).
      - The first image after a load of the sources makes 2,100 new parts
        (36,330 parts before, 38,378 after), the second 196, the third 44.
        The reason: the driver of Julia selects a specialization with no
        machine code whose inferred source is absent, and the image keeps no
        inferred source of a function that no code inlines. A loaded
        process holds those sources, so it does not select them. The new
        functions are functions of the program with their code; they cost
        about 5 s once, and the later images take their parts.
      - The parts that do not hold when no source changed (41 of 36,330;
        the reason `:deep`, the identity of the code in depth): they are
        functions of groups that call each other (25 of the lowering code of
        Julia, 15 of its compiler, 3 others). A function of such a group
        that has no part is inferred again in the process, and inference of
        one member with the others in the cache can give another result
        than the inference of the whole group. The identity in depth of its
        callers then differs from their records. So the check is right, and
        no wrong code comes: the writer infers and compiles those callers.
        In the next build the callers have a source and get a new part, and
        the other members fail in turn. The cost is the compilation of
        about 41 functions in each such image.
      - A remedy that I did not build (it is the knowledge of the producer,
        carried by the manifest): the manifest names the version of the part
        that the image took for each function. With a token that ties the
        manifest to its image, a valid code instance of the image can take
        that part with no check, as a loaded process takes the part of its
        session. It also removes the check time of each part. It is for the
        owner to decide after the measure of W4.
      - The measure on projectured (W4; the command in a job with 7 cores
        and a cap of 30 GB, 6 image threads, a machine with little other
        work; wall time of the command):

        | build | way | first measure (`5548952`) | second measure (`bb65b97`) |
        |---|---|---|---|
        | the first build | the first build | 2,417 s | 2,402 s: the normal build 1,489 s, the loaded process 879 s (prepare 759 s), the link 12 s, the results 21 s |
        | the body of a kernel function | a file of changes | 6.7 s | 6.8 s |
        | a new global variable | the whole image, from the image of before | 751 s (prepare 606 s) | 221 s: the process of the changes 16 s, the process from the image 182 s (apply 71 s, prepare 69 s, save 40 s), the link 14 s, the results 8 s |
        | the body of a kernel function, with the two checks | a file of changes | 16.4 s | 16.4 s |
        | a new exported function, a `using` of its name, a call in another module | the whole image, from the image of before | 668 s (prepare 543 s) | 170 s: the process from the image 138 s (apply 60 s, prepare 46 s, save 29 s) |
        | the body of a kernel function, with the two checks | a file of changes | 16.5 s, and the executable stopped at its start | 16.5 s, and the executable runs |
        | another value of the global variable | the whole image, from the image of before | 659 s (prepare 537 s) | 171 s: the process from the image 140 s (apply 59 s, prepare 49 s, save 30 s) |
        | no edit, the whole image asked for | the whole image, from the image of before | | 96 s: the process from the image 74 s (apply 0.4 s, prepare 42 s, save 29 s), the link 14 s, the results 7 s |

        The whole image from the sources took 929 to 937 s for such an edit.
        My estimate of 125 to 140 s was too low: it had no apply in the
        process from the image (59 to 71 s) and a smaller check of the
        records. Each build took the expected way, each executable of the
        second measure runs, no check of an apply found a miss, and a
        process with each new image prints the new values. The process from
        the image has 2.7 to 3.1 GiB resident before the save; the largest
        process of such a build has 9.8 GB; the first build needs a job of
        30 GB. The images have 1,024 MB (the first build) and 1,038 to
        1,042 MB.
      - The fault that the first measure found (`857d1cf`). The process
        from the image deletes each method that an edit removed, and the
        image that it writes holds such a method as one that dispatch does
        not find. The selection of the next file of changes listed it as
        deleted by its own session, and the load of the file deleted it
        again: the executable stopped at its start ("Method of #2 already
        disabled"; on projectured a closure of an export statement that the
        apply evaluated again). The look at the start of a session now
        holds the methods that dispatch does not find then
        (`ChangesLook.gone`), and the selection lists only a method that
        dispatch found at the look. The gate of the command got the case
        (the edit of a whole image also removes a function); it fails there
        without the correction and passes with it.
      - The 500 s in the selection (`bb65b97`). One step of the stock
        selection (`Compiler.infer_all_method_defs!`) asks for the code of
        each method by its declared signature, and one such question reads
        each method of the function (`jl_matching_methods` with no limit).
        projectured has functions with more than 1,000 methods, one for
        each document type (`_declared_value_types`, `get_document_family`,
        `get_document_cell_type`): 3,339 questions take 0.15 to 0.28 s
        each, 499 s in all, in one thread. The answer of the step for a
        method of the image is in the image: the specializations with their
        marks and their code. So the writer keeps the world of the time
        when it took its pairs (`ImageWriter.base_world`), and
        `image_selection` asks only for the methods of a later world. A
        check in one process on the image of projectured: the selection
        without the step (0.35 s) gives the same 176,263 items as the
        selection after the step (482 s). The loaded process of a first
        build still runs the step for each method (500 of its 879 s), as a
        stock build of a system image of projectured does.
      - The cause of that step time, from a session on the faults of stock
        Julia (2026-11-30; the owner created the issue JuliaLang/julia
        #65360). The time is not in a walk of the methods. It is in the
        order of the matches of one lookup (`sort_mlmatches`), because the
        declared signatures `(::Type{<:S_i})` of such a function all meet
        at `Type{Union{}}`. One more method `f(::Type{Union{}})` removes
        it. On the Julia of CompilerServer.jl (1.15.0-DEV.911, one core, a
        load of 1 to 2), for a function with 400 such methods: the step
        takes 12.7 s without that method and 0.0011 s with it; with 800
        methods and that method 0.0022 s. On Julia 1.13.1 that method does
        not help (the measure of that session). Nobody measured this on
        projectured. It adds a method to each such function of projectured,
        so the owner decides. If it holds there, the loaded process of a
        first build loses about 500 of its 879 s.
      - What the driver makes new in such a process, by a probe on the image
        of projectured: its three passes take 1 s. The 55,000 to 72,000
        "new" code instances of its count are functions with a constant
        answer, which need no inference.
      - Where the 170 s of the third image go: the process of the changes
        9 s; in the process from the image the apply 59 s, the prepare 49 s
        (about 40 s of it are the check of the records of the 127,000
        parts: 38 s by the debug line of the provider in the build with no
        edit) and the save 30 s; the link 14 s; the results 7 s.
      - The apply in the process from the image is the largest part, and
        its cause is not fully found. The trial runs there again with each
        candidate: 30 to 37 s, against 5 to 11 s for the same candidates in
        the process of the changes. On the sources of the measure it runs
        two times: two workload statements (`@compile_ahead` in
        ProjecturedJulia and in ProjecturedBuild) give another value in
        each process, and the evaluation of one of them gives a name that
        the rule of the reach did not touch.
      - The first whole image after a first build makes about 29,000 new
        parts when the store does not hold them (29,361 in the first
        measure, 44 s more in its prepare; 58 in the second measure, whose
        store held them). The later images make 2 to 1,804.
      - The Julia that the package runs on is the tree
        `julia-compiler-server` (`d7634dd080`), and its driver differs from
        the driver of the tree that holds this plan: read the sources of
        the driver there.
      - Open after this step, each for the owner to decide: the apply in
        the process from the image (59 to 71 s); the check of the records
        (about 40 s; the remedy with the token above); the same 500 s of
        the stock step in the first build. The floor of the way is the
        write of the image, the link and the results: about 50 s on
        projectured.

- [ ] **SX. The two costs of the whole image from the image of before** (the
      owner, 2026-11-27, on "Do I take the two remaining costs of the whole
      image next: first the second check of the edit in the new process
      (59 s), then the check of the stored functions (about 40 s)?": "Yes").
      The owner approved the work before the parts below were written. The
      parts X1 to X5 and the decisions E1 to E8 are proposed by the assistant
      (E1 to E6 on 2026-11-27, from the probes below; E7 and E8 after the
      first run of the measure).

      The target: a whole image of projectured from the image of before in
      about 90 s for an edit, against 170 s after step SW. My estimate, not
      measured: the apply 59 s to about 9 s, and the check of the records 40 s
      to about 15 s.

      What the probes found (2026-11-27, each in a process that starts from
      the image of projectured of the second measure of W4, in the output mode;
      the machine had a load of about 67 from other sessions, so each time is
      about two times that of a machine with no other work):
      - The cause of the first cost. The process from the image runs in the
        output mode of an image build, and so do its copies for the trial. The
        results of the image, which the trial compares with, come from a copy
        of a process outside the output mode. A form that asks for the mode
        gives another value in the two: `@compile_ahead` of projectured calls
        `PrecompileTools.is_generating_output()`, and in the output mode it
        compiles the recorded calls of its package (4,555 and 3,186 calls for
        the two packages whose lists do not resolve) and answers a text. So
        the trial finds two differences that the edit did not make. It
        evaluates each such form three times, the evaluation gives a name
        that the rule of the reach did not touch, so the trial runs again
        with each candidate, and the process then evaluates the two forms
        again.
      - The same apply (another value of the global variable) in a process
        from the image: 117 s in the output mode (the trial two times, 2
        candidates differ, 3 expressions applied; largest process 6.4 GB),
        and 16.5 s with the output option cleared for the time of the apply
        (the trial one time, no candidate differs, 1 expression applied;
        largest process 2.1 GB).
      - Where the check of the records goes (92,109 names, 1,078 MB of
        records; the stages of `apart_record_holds`, 91 s in all under that
        load): the identity of the code in depth 41 %, the decode of the
        records 29 %, the types 10 %, the edges 6 %, the read of the files
        3 %, the globals 3 %, the list of the versions 2 %, the method 2 %,
        the summary, the access time, the object file and the slots 3 %.
        92,105 parts hold; 4 do not (the identity in depth). For each name,
        the newest version of the pool is the version that the manifest names.
      - Inside the decode (a sample of 4,109 records): the entries take 67 %
        of the time (their edges and their globals, which only the check
        reads), the callees 14 %, the keys of the slots 7 %. The definitions
        of the types are 42 % of the bytes and 5 % of the time.

      The design:
      - E1. A copy of a process for a check leaves the output mode: it clears
        the output options of its own process before it evaluates. So the
        trial compares like with like in each kind of process: the results of
        the image, the trial of the process of the changes and the trial of
        the process from the image all come from an evaluation outside the
        output mode. The process itself stays in the output mode, and it
        evaluates the changes of the edit there, as a load of the sources
        does. Rejected: the whole apply outside the output mode (a form of the
        edit that asks for the mode would get another answer than at a load
        of the sources); results of the image made in the output mode (each
        trial of each process would run the workload forms that it reaches,
        and a file of changes would take that time too).
      - E2. A limit that stays, and that a file of changes has today: the
        trial does not see what an edit changes in the result that a form
        gives only in the output mode (the count of the recorded calls that do
        not resolve). Such a form keeps the value that the image holds, until
        an edit changes its text or a build loads the sources.
      - E3. The manifest of a product names the image whose writer wrote it,
        by the identity that the image holds (`CHANGES_IMAGE`). A process that
        starts from the image with that identity takes, for each valid code
        instance of the image, the version of the part that the manifest
        names, with no check of the code of the record: the image holds the
        code of that version for that code instance, and Julia made the code
        instance invalid if an edit changed what its code depends on. It is
        the rule of the session of a loaded process (`ApartSession`), carried
        from the writer of the image to the next process by what the writer
        wrote on disk already.
      - E4. What stays in that way: the read of the record, the method and
        the types of the record against those of the code instance (two
        methods of one place and one signature have one name), the object
        file, and the slots, which resolve with their own guards. What goes:
        the list of the versions, the types, the globals, the edges, the
        identity in depth, and the access time (the manifest keeps the part
        in the store). A code instance that fails one of the checks that stay
        takes the full check.
      - E5. With no such identity, each part takes the full check as before:
        a manifest of an older format, a manifest of a build that failed
        after it wrote the manifest, a store with another manifest.
      - E6. A part whose identity in depth differs (4 on projectured with no
        edit, 41 on the small test project) serves its code instance of the
        image again: its code is the code that the image holds for that code
        instance. The link of the table still drops a part that calls a name
        that the new image does not define.

      - E7 (2026-11-28, after the first run of the measure). The process
        from the image runs with object ids from addresses
        (`--deterministic-object-ids=no`), and a copy leaves the output mode
        only in a process with such ids. The reason: with
        `--deterministic-object-ids=yes`, Julia gives an object that the
        process made a fixed id in the output mode and an id from its address
        outside it, at each call. So a copy that leaves the output mode gives
        each such object another id, and each table by object id that the
        process filled before the copy finds no key there. An object of an
        image has the id that the image stores, in each mode. The fixed ids
        make two loads of the same sources fill each table of an image in the
        same order; the image of a process from an image holds the history of
        its edits, so it is no image that a load of the sources gives again.
        A copy of a process with fixed ids (a loaded process that stays) stays
        in the output mode, as before this step: it has no results of an image
        to compare with. Not chosen, because it is a change of Julia and needs
        the decision of the owner: Julia fixes the way of the ids at the start
        of the process, so that a copy of each process can leave the output
        mode.
      - E8 (2026-11-29, for fault 2 of the first run). A process that writes
        no image says why, and the command names that reason in its error:
        the loaded process prints a line `EN <reason>` as the process from the
        image does; the reason of a fork that wrote no image is its exit code
        and the first line of its log; `image_save` answers an exit code (the
        code of the fork, or 128 and the number of the signal) in place of the
        status of the wait, stops with the reason of the system when the fork
        fails, and waits again when a signal ends its wait. Before, the
        loaded process ended with the low byte of the status of the wait, so
        a fork with the exit code 1 gave the exit code 0, and the command
        said only "the loaded process wrote no image, see <log>". A fork of
        the package (the fork that writes an image, a copy for a check) now
        ends when its parent ends (`rc_end_with_parent!`, the parent death
        signal of Linux): it has work only for that process, and it holds a
        copy of its memory. The build
        that failed does not run again alone with the code of the first run:
        the second run of the measure ends with a build that the apply
        refuses (the exported name leaves the export list again), so the
        command loads the sources there, and each build of the measure keeps
        the logs of its processes. The reason: a job with a cap of 30 GB
        waits for hours, and the job of the repeat held the code of the
        package unchanged for that time.

      Not in this step: a decode of only the fields that the table needs
      (about 8 s more on projectured by the probe; it needs a change of the
      codec or of the format of the store); one process in place of two; the
      answer of the trial of the process of the changes, carried to the
      process from the image (about 6 s).

      The parts:
      - [x] X1. A copy leaves the output mode (`src/replay.jl`), with a unit
            test. The gate of the command gets a constant that asks for the
            mode: without the correction, the check of the stored results
            names it in the process from the image.
            Built 2026-11-27 (CompilerServer.jl `9c57317`; the gate case in its
            final form is in `a8f2e39`). Open again 2026-11-28: the measure
            found a fault of this part (the object ids, the facts below). The
            repair is E7, with a unit test and a new step of the gate.
            The repair is built 2026-11-29 (CompilerServer.jl `b5700e9`). In a
            worktree of its own (6 cores, a load of 6 on the machine): 270
            unit tests pass; the gate of the command with the code of before
            the repair fails at its new step with the refusal of fault 1 ("C3
            part3.jl:156 gate_reads_two: its evaluation in the program of
            before the edit defines other methods than the program holds for
            it"), and with the repair it passes each of its builds. The four whole
            images from the image of before take 24.8 s, 17.5 s, 16.5 s and
            17.0 s.
            Done 2026-11-29: each gate of X3 passes with the repair.
      - [x] X2. The manifest names its image, and a process from that image
            takes the parts of the manifest (`src/store.jl`,
            `src/provider.jl`, `src/image.jl`, `src/executable.jl`), with unit
            tests. The line of the process names the count of the parts that
            it took in this way.
            Done 2026-11-27 (CompilerServer.jl `a8f2e39`). 269 unit tests
            pass.
      - [x] X3. The gates: the unit tests, the gate of the command, the
            changes gate with the three checks and with the rules alone, the
            cases gate, and the two gates of the image writer.
            Open again 2026-11-28: each gate runs again with the repair E7.
            Done 2026-11-29 with E7 and E8 (CompilerServer.jl `5a42500`; one
            job with 6 cores and a cap of 13 GB, 37 minutes, a load of 2 to 7
            on the machine; the largest memory of the job 12.5 GB): 282 unit
            tests pass; the gate of the command passes each of its builds,
            and its four whole images from the image of before take 21.0 s,
            16.6 s, 16.2 s and 16.7 s; the changes gate passes with the three
            checks and with the rules alone; the cases gate passes (57 cases,
            44 applied, 13 refused, no fault); the gate of the image of a
            loaded process and the gate of a system image with parts pass.
            The line of the gate for a base folder with no state now names
            the reason of each process ("the process from the image of before
            wrote no image: the process failed: ...").
            The run of 2026-11-27 (CompilerServer.jl `a8f2e39`): 269 unit tests
            pass; the gate of the command passes its 20 builds; the changes
            gate on the small test project passes with the three checks and
            with the rules alone; the cases gate passes (57 cases, 44
            applied, 13 refused, no fault); the gate of the image of a loaded
            process and the gate of a system image with parts pass.
      - [ ] X4. The measure on projectured by the command, as in W4: a first
            build, then a new global variable, a body edit with the two
            checks, a new export, a body edit, another value of the global
            variable, and a whole image with no edit. Each time by step, the
            memory, a run of each executable.
            The first run, 2026-11-28 15:10 to 16:42 (CompilerServer.jl
            `a8f2e39`; the job waited 21 hours for a cap of 30 GB), found two
            faults (the facts below). The measure runs again with the repair.
            The second run did not start (2026-11-29 03:30 to 2026-11-30
            03:30, CompilerServer.jl `5a42500`): its job waited 24 hours for
            memory, and the wait ended. A job with a cap of 30 GB starts when
            36 GB of memory are available (the cap and the reserve of 6 GB of
            `bounded-run`). In those 24 hours the machine had at most 28.6 GB
            available, and at most 24.0 GB in the two hours with only one
            small job of another session (a cap of 9 to 14 GB). The processes
            outside the jobs hold about 26 to 34 GB of the 62.5 GB: an IDE
            process with 7 GB, the editors, the sessions, the processes of
            the second account. So the measure needs memory that only the
            owner can free. The owner, 2026-11-30: "I'm doing a lot of stuff
            now in the background now, so this should wait." So no job of
            the measure waits or runs now: the wait of the job is stopped,
            and the measure starts when the owner says that the machine is
            free.
            The measure can not take the build of the first run: the image of
            the base folder holds the code of the package of its build (the
            process from the image takes the package as a root module of the
            image), so the print of the package is an input of the build, and
            a build with the code of now starts with a first build. A
            smaller cap is not enough: the job of the first run reached
            27.1 GB in its first build and 29.3 GB in its whole image from
            the sources, and the last build of the second run is such an
            image.
      - [ ] X5. The documents: `docs/architecture.md`, `STATUS.md`.
            The mechanism, the probes and the numbers of the small test
            project are in both (CompilerServer.jl `85ed865`). The table of
            the measure on projectured comes with X4.

      Facts found in the work (2026-11-27):
      - The names in the code: `rc_leave_output_mode!` (a copy clears the
        five output options of its process), the field `image` of a manifest,
        `ImageWriter.identity`, `ApartSession.image_versions` and
        `taken_by_image`, `apart_image_part` (the way with no check of the
        code), `apart_object_of_image`. The line `EP` of the process says
        "held N (K by the manifest of the image)".
      - The gate case of X1 needed two tries. A trial compares a constant
        only when its initializer names a name of the program, and only what
        comes after an edit in the load order. So the constant of the gate
        calls a function of the project, at the end of the last package, as
        the workload statement of projectured calls a function of a tracked
        package. Without the correction of X1 the gate then fails at its
        first whole image from the image of before: "STORED MISS: GenApp.jl:138
        gate_wrote_image gives another result in this process than the
        results of the image hold". The digests of the gate leave the constant
        out: a load for a digest runs outside the output mode.
      - "A code instance of the image" is an object of the image
        (`jl_object_in_image`), not a code instance with the image flag. The
        flag is only on a code instance with machine code. A function with a
        constant answer has none: 8,349 of the 36,154 parts of the small test
        project, which the first form of X2 left to the full check.
      - A check of X2 on the image of projectured (a probe in a process from
        the image, 2 cores, a load of 7 on the machine): the list of the
        driver has 127,783 names, and the manifest names 127,371 of them as
        objects of the image. For 127,367 the way with no check gives the
        part that the full check gives, with the same slots (6 of them have a
        slot that is a copy of a value in each read). For 4 the full check
        refuses the part (the identity in depth), and the new way serves it
        (E6). The new way takes 18.3 s, and the full check of the same names
        41.4 s.
      - The gate of the command on the small test project with both parts
        (6 cores, a load of 4 to 5 on the machine at its start; wall time of
        the command): the three whole images from the image of before take
        20.4 s, 17.0 s and 16.3 s, against 22.6 s, 20.3 s and 19.2 s after
        step SW. The prepare takes 7.8 s, 4.9 s and 4.6 s, against 9.9 s,
        8.4 s and 7.3 s. The process takes 36,155 of 36,155 held parts by the
        manifest of its image, then 38,309 of 38,314, then 38,482 of 38,482.
        The apply takes 0.3 to 0.5 s there, as before: the test project had
        no form that asks for the mode.
      - The first run of the measure on projectured (X4; 2026-11-28, the
        command in a job with 7 cores and a cap of 30 GB, 6 image threads,
        CompilerServer.jl `a8f2e39`; wall time of the command). The builds up
        to 15:54 ran with a load of 2 to 4 on the machine, the builds after
        16:10 with a load of 10 to 37, so their times are no result:

        | build | way | time | after step SW |
        |---|---|---|---|
        | the first build | the first build | 2,418 s: the normal build 1,479 s, the loaded process 903 s (prepare 775 s, save 62 s), the link 13 s, the results 23 s | 2,402 s |
        | the body of a kernel function | a file of changes | 7.3 s | 6.8 s |
        | a new global variable | the whole image, from the image of before | 148.5 s: the process of the changes 17.3 s, the process from the image 109.5 s (apply 15.6 s, prepare 51.6 s, save 39.7 s), the link 13.9 s, the results 7.1 s | 221 s (apply 71 s, prepare 69 s, save 40 s) |
        | the body of a kernel function, with the two checks | a file of changes | 16.6 s | 16.4 s |
        | a new exported function, a `using` of its name, a call in another module | the command failed after 999 s | fault 1 and fault 2 below | 170 s |
        | the body of a kernel function, with the two checks | the whole image, from the sources (the base folder had no image) | 1,360 s (a load of 36) | 16.5 s |
        | another value of the global variable | the whole image, from the image of before | 286 s (a load of 11 to 38; apply 16.6 s) | 171 s |
        | no edit, the whole image asked for | the whole image, from the image of before | 123.8 s (a load of 38; apply 0.6 s, prepare 45.4 s, save 46.5 s, link 16.7 s, results 8.8 s) | 96 s |
        | another value of the global variable, the whole image asked for | the whole image, from the image of before | 119.7 s (a load of 18; apply 9.6 s, prepare 43.0 s, save 39.0 s) | 158 s (apply 58 s) |

        The apply in the process from the image takes 9.6 to 16.6 s, against
        58 to 71 s: the trial runs one time, and no candidate differs that no
        edit changed. No check of an apply found a miss.
      - Fault 1 of the first run, a fault of X1: the process from the image
        refused the edit with the new exported function ("C3 Display.jl:44
        read_measure_added: its evaluation in the program of before the edit
        defines other methods than the program holds for it"). A probe with
        the same kind of edit shows the queue of the trial: the `using` line
        and the new method are in the queue, and the trial puts each of them
        in a second time, as an expression of before the edit that is
        evaluated again. The queue finds an item by its object id
        (`queue.queued`). The process filled it in the output mode with fixed
        ids, and the copy, outside the output mode, computes the id of the
        same item from its address (`jl_object_id_`, `src/builtins.c`: the
        fixed id only when `jl_generating_output()` holds). The check of the
        expressions of before the edit then refuses the new method: the
        program of before holds no method for it. The same apply with the
        whole process outside the output mode applies the 6 expressions. The
        gate of the command did not have such an edit. The repair is E7.
      - Fault 2 of the first run, cause not found: after the refusal the
        command loaded the sources, as D7 of step SW says, and the loaded
        process wrote no image. The command ended with an error after 999 s.
        Its message did not name the exit code of the process, and the next
        build removed the logs. What the numbers of the job say: the
        processes of the build used 919 s of processor time, which is the
        process of the changes, the process from the image and a loaded
        process up to the end of its prepare (837 s in the first build); the
        largest process had 12.7 GB, and a loaded process whose fork writes
        the image has 15.8 GB; the memory of the job did not rise as it does
        in a save. So the process stopped at the start of the save. The job
        had no kill for memory, and it was far from its cap. The next build,
        20 minutes later, loaded the same sources with the same store and
        wrote its image (1,360 s), so the sources and the store are not the
        cause. The swap of the machine was full, and the load went from 4 to
        35 in those minutes. Two faults of the code hide such a cause, and
        E8 repairs both: `image_save` did not check the answer of `fork`
        (with no fork, the wait answers at once with the status 0), and the
        loaded process ended with the low byte of the status of the wait
        (0 for a fork with the exit code 1).
        Found 2026-11-29: the job had 13.7 GB of memory in the first seconds
        of the next build, and 3 to 4 GB five and ten minutes later. That
        suggests that the fork that writes the image still ran when the
        command had ended: the loaded process ended while its fork worked,
        because a signal ended it or because its wait ended early. The
        machine runs `earlyoom -m 10,5 -s 10,5`: with a full swap it sends
        SIGTERM to the process with the most memory when less than 10 % of
        the memory (6.3 GB) is available, and the loaded process is such a
        process. The log of that service needs the rights of an
        administrator, so this cause is likely and not proved. E8 covers both
        ways: the error names the exit code of a process that a signal ended
        (143 for SIGTERM), the wait repeats, and the fork ends with its
        parent.
      - The check of the records by the manifest of the image, by the code of
        the package in a process from the image of projectured (a probe,
        2026-11-28, one core, a load of 25 to 60 on the machine, so the wall
        times are no result): the process with the manifest of its image uses
        40 to 47 s of processor time in all, and the process with the full
        check 73 s. So the 38.5 to 38.9 s that the provider took in the two
        last builds of the first run are the load of the machine, not the
        full check.
      - What is left of the 18 s: the decode of the records 13.1 s, the read
        of the files 1.5 s, the summary, the object file, the method and the
        slots 1.0 s. A decode of only what the table and the method check
        need takes one third of the decode (a sample of 12,737 records:
        0.45 s against 1.36 s; 24 MB against 122 MB), so it would save about
        9 s more. It is not in this step.

- [ ] **SY. An edit that makes a statement give another result** (the owner,
      2026-11-30: "Yes, start the design of item 2", where item 2 of the list
      of what a switch from the merged branch needs is "seconds, not minutes,
      for an edit that needs the whole image"). A design with the owner, one
      question for each message. The facts, the options and a diagram are in
      section 11.6 of `docs/architecture.md` of the package.

      The answers of the owner (2026-11-30):
      - On the scope, an exported name that comes and one that leaves: "yes,
        the first two row is ok for now".
      - "but there's the overlay write option, did you forget about that?
        there are different ways to write a binary". The section sets the
        overlay of the merged branch beside the file of changes.
      - "wait, how about storing the names with reflection after each compile
        ourselves and compare that?" The file of changes does this compare
        now (`changes_new_shown`). The part that is not there is the proof
        that the statement wrote nothing else.
      - On "Do I probe this way: the compare of names that the package does
        today carries the change, and a check of the written memory pages
        proves that the loop wrote nothing else?": "Yes, probe it".
      - On "Do I design the check with this rule: a changed word is accepted
        when its owner is a compiler cache or a table that the compare of
        names reads, and any other owner gives the whole image?"
        (2026-12-01): "Yes, design it with that rule".
      - On "Do I design it this way: before the loop of `KernelModule` runs
        again, the build takes back each export of `KernelModule` that no
        `export` line of `KernelModule` gives. Then the loop runs and gives
        the exports of now, and the compare of names finds that
        `get_clock_time` left." (2026-12-01): "Yes, design it that way".

      The probe. It is a script, with no change of the package. Its four
      questions: (1) does the operating system name each page of the image
      that the process wrote; (2) which objects differ after the loop runs
      again, and of which kinds; (3) can the package tell what the statement
      wrote from what the runtime wrote for itself; (4) how long does the
      compare take for an image of 1 GB. The parts are proposed by the
      assistant.

      - [x] Y1. The script: a process from an image of the small test
            project, the pages of the image that a statement writes by the
            soft-dirty bits of Linux and by a compare of the bytes with a
            copy, and the object of each word that differs.
            Done 2026-11-30: `/var/tmp/cs-probe-pages/pg_probe.jl`. The
            image has no index of its objects in the process, and a search
            for a header before a word gave wrong objects (much of the image
            is raw data). So the script lists each word of the image that
            holds an address of the image: the start of the thing that holds
            an address is the greatest such pointer that is not above it,
            and the holders of that pointer are the owners.
      - [x] Y2. The runs, each in a process of its own: an empty statement; a
            run of the garbage collector; the loop with no new name; the loop
            with a new exported name; the loop with a new name and a `push!`
            into a list of the image; a first call of a function.
            Done 2026-11-30, with four more cases on the small test project
            (a store into an item of a list, a new function, a new function
            with a docstring, a global variable of the session) and three on
            the image of projectured of the last measure
            (`/var/tmp/projectured-julia-sn-depot/command/app.build/base/sys.so`,
            a mapping of 821 MB) with the loop of `KernelModule.jl` from its
            source file: the loop again; the loop after a new `export` in
            `AgentModule`; the same with a `push!` into
            `DocumentModule._VECTOR_PROTOCOL`. The process on projectured has
            1.9 GB at most and takes 6 to 7 s.
            - In each of the 13 cases no page whose bytes differ is without
              the bit.
            - The loop of projectured: 142 to 147 pages with the bit, 57 to
              64 pages that differ, 75 to 85 words, of 210,268 pages. The
              small test project: 72 to 75 pages with the bit, 52 to 54 that
              differ, 69 to 75 words, of 48,021 pages. The loop writes this
              also with no new name, because each evaluation makes the
              closure type of its generator and its methods again.
            - Each word has an owner in one of three classes: a cache or an
              edge list of the compiler; a table that the looks read (the
              definitions of the method table, the tables of a module, a
              binding, the store of the docstrings); the data of a global of
              the program. Only the cases with a `push!` or a store into a
              list have a word of the third class (1 to 4 words). The type
              of the object does not tell the class: a `Vector{Any}` is in
              the first class and in the third.
            - A write into an object that the session made changes no page
              of the image.
      - [x] Y3. The times for the image of the small test project and for
            1 GB of memory: the clear of the bits, the read of the bits, the
            compare.
            Done 2026-11-30, one process on one core, a machine load of 3.5
            to 4. The image of projectured: the clear 4.4 to 4.7 ms, the
            read 6 to 8 ms, the loop 13 to 23 ms, a compare of each page
            with a copy 44 ms, the copy 105 ms. The small test project: 1.2,
            2 to 3, 7 to 8, 10 and 25 ms. A plain array of 1 GiB: the clear
            4.6 ms, the read 10.6 ms, the compare of each page 55.6 ms, of
            the pages with the bit only 0.1 ms, a checksum of each page
            112 ms, a copy 133.5 ms, one pass that finds the words that hold
            one of 500 addresses 146 ms with a bit table and 2.2 s with a
            plain search.
      - [ ] Y4. The same on a build of the small test project that has the
            loop in its sources, through the process of the changes of the
            package, with the object log of the image. It needs a first
            build, in a job of 13 GB.
            Not run on 2026-11-30: the machine had 11 GB available, and such
            a job starts with 19 GB. The run on the image of projectured
            covers the loop and the image; it does not cover the check in a
            copy of the process of the changes.
      - [x] Y5. The answers in section 11.6 and in `STATUS.md`, and the next
            question to the owner.
            Done 2026-11-30: the answers are in section 11.6 (CompilerServer.jl
            `e0303ec`), and the report went to the owner with the question of
            the rule.

      The design of the check, with the rule of the owner (2026-12-01). The
      parts are proposed by the assistant. No part changes `src/`.

      - [x] Y6. A strict way to the owner of a word. The search for pointers
            of the probe can name a wrong owner, so a build can not accept a
            word by it. The way to test: a walk over the typed fields of the
            tables of the runtime (each method, method instance, code
            instance, type name, the method table, each module, binding and
            docstring) gives the address range of each object that the rule
            accepts. Does each word of the 13 cases fall into such a range,
            and each word of the data of a global into none? The count of the
            ranges and the time of the walk on the image of projectured.
            Done 2026-12-01: `/var/tmp/cs-probe-pages/pg_owner.jl`, each case
            in a process of its own on one core, a machine load of 5. In
            each of the 13 cases each word that differs is in a range of the
            walk. projectured, the loop of `KernelModule.jl`: 63 words in a
            cache of the compiler, 5 to 8 in a table that a look reads, 11
            to 12 headers with only the bits of the collector, 1 word of the
            counter of the generated names of `KernelModule`, and 3 words of
            data only in the case with a `push!`. The rule refuses only the
            cases that write the data of a global (the `push!`, the store
            into an item of a list). The walk on the image of projectured:
            5.48 million ranges of 4.89 million objects and lists, 386 MB of
            the 821 MB, 1.41 to 1.42 s compiled (4.8 to 4.9 s the first
            time, with its compile), the sort 0.26 to 0.49 s, the process
            2.8 GB at most. The small test project: 1.37 million ranges,
            82.8 MB of 187.6 MB, 0.30 to 0.34 s. The first run left 10 to 12
            words with no range and 1 word at a name of `Base`: a list of
            the runtime with a hash index holds the index as its first item
            (`src/typemap.c`, `src/idset.c`), and the back edge list of a
            name is a list of the compiler in each module (the loop adds a
            back edge to `Base.getfield`). The walk reaches both now. A
            word of the data of a global is in a range only when the global
            holds the list itself, with a label that the rule refuses; a
            word below it is in no range.
      - [x] Y7. The content of before. The check needs the bytes of each
            written page from before the evaluation. A copy of the process by
            `fork` holds them with no copy of the memory. The time of a fork
            of the process on the image of projectured, and the time of the
            loop while the copy lives.
            Done 2026-12-01: `/var/tmp/cs-probe-pages/pg_fork.jl`, one
            process on one core, a machine load of 5. projectured (0.9 GB
            resident): the fork 32.4 to 33.1 ms, the clear of the bits
            3.6 ms, the loop 24.8 to 26.0 ms with the copy and 21.3 to
            25.5 ms alone, the read of the bits 15.5 to 15.6 ms, the
            content of before of 139 to 148 pages from the copy and the
            compare 4.7 to 5.5 ms, the end of the copy 31.8 to 32.5 ms, all
            113 to 115 ms; 71 to 83 words differ, as with a full copy of the
            image. The small test project (0.3 GB): all 22 to 33 ms. The
            image of projectured holds the package of its build, which has
            no `rc_end_with_parent!`, so the script has the three steps of
            the fork of the package itself.
      - [x] Y8. The design in section 11.6, with a diagram of the process:
            where the check runs, who holds the content of before, who finds
            the owner, the classes, the way back to the whole image, the
            gates, and what stays open.
            Done 2026-12-01 (CompilerServer.jl `b160349`,
            `docs/diagrams/written-pages-check.svg`; the numbers of Y6 and
            Y7 are in it at `fdaafea`). The decisions that the assistant
            proposes:
            - The check runs in the process of the changes, around the
              evaluations of the apply, and only when the queue holds an
              evaluation again that the file does not carry by its kind
              today (X, D2, E1). Each other edit runs as today.
            - A copy of the process by `fork` holds the content of before
              (the way of the trial, `rc_in_fork`), and the soft-dirty bits
              name the pages.
            - The owner of a word comes from an owner map: a walk over the
              typed fields of the tables of the runtime, made one time for
              each image by the results process, with each range by its
              place in the image. A word in no range gives the whole image.
            - One more accepted class than the rule names: the state of this
              package, because the apply writes its own ledgers. Not probed.
            - A process that can not fork, and a kernel with no such bits,
              give the whole image, as today.
            - The counter of the generated names of a module is an
              accepted word, and the file carries its value: the install
              moves the counter of the program forward to it. This is the
              one new item of the file. The file of today does not hold the
              counter, also for a new method with a closure.
            Found in the design, and open:
            - The check does not see a write into memory outside the image.
              An `__init__` function that gives a list of the image a new
              store at the start of the process makes such memory. The
              carried kinds of today have the same limit.
            - The tests ran one statement alone. The check in a build (Y4)
              shows each owner that a real apply writes.
            - A name that leaves. The runtime can take an export back
              (`Base.set_binding_visibility!`, stock Julia 1.14), the package
              does it for a name that leaves an `export` line, and the file
              carries it. The part that is not there: which names a
              statement exported before the edit and not after it. The trial
              refuses such an edit today (`rc_trial_parts!`).
      - [x] Y9. The design for a name that leaves, in section 11.6, with a
            diagram of the process.
            Done 2026-12-01 (CompilerServer.jl `3f6bf7f`,
            `docs/diagrams/name-leaves.svg`). Not built and not tested. A
            fact of the Julia source decides where the take back is done:
            when the export mark of a name goes away, Julia marks as invalid
            the code that depends on the name (`jl_module_set_visibility`).
            So a take back of each export that a statement gave, in the
            process of the build, makes the build compile a large part of
            the program again. The decisions that the assistant proposes:
            - The record of the image keeps, for each statement, the names
              that the statement gives to its module. The results process
              finds them in one more copy of the process for each statement
              of a module with such marks: it takes the marks back,
              evaluates the statement, and reads the marks that came back.
            - A module is covered when each of its marks that no export line
              gives comes back by a statement of that module. An edit that
              needs a take back in a module that is not covered goes the
              slow way of today.
            - The take back of each such mark is done in the copy of the
              trial. The print of the statement then shows the names of now,
              and a statement of a module above is the next candidate by the
              rule of today.
            - The process of the build evaluates the statement again as
              today, and then takes back only the names that the statement
              gave before and does not give now, when no export line and no
              other statement of the module gives them.
            - The file of changes needs no new item: the compare of names
              finds the name, and the file carries it as a removal.
            Not known: the cost of the record for projectured, whether each
            module of projectured is covered, and the size of what the take
            back of one name makes invalid.
      - An idea of the owner for a package binary (2026-12-01): "how about
        appending the new method to the file and making the old method not
        present in the file. [...] we could replace the method with one with
        a different unused name and minimal body. Would this work?" The
        facts that the assistant read in the Julia source (not run):
        - A package file holds one list of the methods that the load makes
          active (`extext_methods`, with a list of records beside it). A
          method that is not in the list is in no method table. So the hide
          needs no method with another name: the old method leaves the list.
        - A file that holds a method and a second method with the same
          signature stops the build of each package above it: the load makes
          both active, and `method_overwrite` (`src/gf.c`) throws "Method
          overwriting is not permitted during Module precompilation".
        - The mark that a method is active (`METHOD_SIG_LATEST_WHICH`) is not
          in the file; the load sets it. The load check (`verify_call` in
          `Compiler/src/reinfer.jl`) refuses each compiled function with a
          recorded callee that has no such mark. So the code that used the
          old method is found, in the file and in the files above it.
        - Stock Julia has no way to add an object to a package file. The
          append is a merge of a small stock file (the file of changes) into
          the file of the package. The file also holds the dispatch facts
          between its own methods as data (the `interferences` sets; "the
          image carries their interaction"), and the merge must give them
          the new method. The machine code needs a new link.
        No decision, no design and no probe yet.
      - The owner on that idea (2026-12-01): "wait with the probe, let's
        talk about this", and: "my idea about the saving was a general
        solution for changing a package file efficiently without rewriting
        the whole from scratch. the idea is about rewriting certain parts of
        the file and appending if necessary, to quickly get a new package
        binary which stock Julia can load for any kind of change. [...]
        This would basically remove the stock Julia change to work around
        the 'Method overwriting is not permitted during Module
        precompilation' error". That change is in the merged branch
        (`jl_reactive_package_patch_owns` in `method_overwrite`, `src/gf.c`):
        its patch file of a package replaces methods of the base file at
        the load. The Julia branch of this package has no such change: the
        process of the changes applies a redefinition while its
        `incremental` option is 0, and sets the option only for the write
        (`changes_set_option!`).
        What the assistant answered: "any kind of change" needs the changes
        from the memory of the process (each word that the edit wrote in an
        object of the file, as the overlay of the merged branch and the
        check of the written pages find them), and not from a list of known
        kinds. The new objects come from the stock writer as a small file,
        and a merge puts them at the end of the data of the package file.
        Limits that the file does not remove: the apply must give the state
        of a load of the edited sources; each file above gets a new header
        at least, because stock Julia trusts that a file with the same build
        id has the same content; the fields that hold a world number need a
        rule for each type; the machine code needs a new link; the file is
        not what a whole build writes. No probe runs. A design talk with
        the owner, one question for each message.
        The owner then (2026-12-01): "let's put this aside".
      - Another option of the owner (2026-12-01): "how about hooking into
        Julia's package loading mechanism and use the our own store instead
        of writing standard Julia packages? can we do that?" The facts that
        the assistant read in `base/loading.jl` of the Julia in use (stock
        master for each item; not run):
        - A package that is registered as loaded is not loaded again
          (`Base.loaded_modules`, `maybe_root_module`). So a process can load
          a package by its own code before the first `using`. The loaded
          process does this for sources (`rc_load_package`).
        - `Base.CACHE_FETCH_HOOK` (stock master, pull request #62568): Julia
          calls it when a package has no valid cache file, before it
          compiles. The hook can only put a standard file into a cache
          folder, and Julia checks the file as each other one. It is not
          called in a build process.
        - `Base.package_callbacks`: Julia calls each one after the load of a
          package, after the `__init__` functions of that package.
        - `jl_restore_package_image_from_file` restores a standard file at
          any path and runs no `__init__`: it answers the modules and the
          list of the init functions, and `Base.register_restored_modules`
          runs them. The program loads its file of changes this way today
          (`changes_load`).
        - No hook gives another data format. Julia makes the objects of a
          program by an evaluation of the sources or by a restore of a file
          of its image format.
        - A build process of stock Julia starts with `--startup-file=no` and
          takes its code from its input, so no hook of a session reaches it.
          A small file that replaces a method stops such a process ("Method
          overwriting is not permitted during Module precompilation").
        What the assistant answered: yes, in this form: the store keeps the
        standard files of the first build with no change, and one small file
        of the edits since then (the shape of the executable of today). A
        loader of the package restores the base file of each tracked
        package, then loads the small file, then runs the init functions.
        Limits: only a process that starts with the hook sees the store; the
        small file must come after each base file that it can change,
        because the load check of a base file trusts the files below it; no
        build process of stock Julia can load a package with its changes.
        No decision, no design and no probe.
        The owner then (2026-12-01): "it looks promising, give me a table of
        what kind of edits would this support and with what expected times
        to compile and load, etc". The assistant gave the kinds of the
        change catalog with the times of the executable of today (the same
        mechanism, with one image as the base), and named what differs with
        package files as the base: the restore of the base files at each
        start is not measured for projectured, and an edit that the small
        file does not carry has no way "from the image of before" (150 to
        170 s): the stock writer writes a package file only from a process
        that loaded the package from its sources, so the edited package and
        each package above it need a normal build.
        The owner then (2026-12-01): "I like this design and the table is
        promising", and "what's the question in more detail?" The question
        of the assistant: which base the design takes first, the one image
        of the whole project (the base of the executable of today) or the
        package files of the first build. No answer yet. A correction of
        the assistant: the start of a process in 0.3 s is a number of the
        small test project; the executable of projectured starts and
        answers in 0.9 to 1.2 s.
        The owner (2026-12-01): "Yes, design option 1 first". The work is
        step SZ.

- [ ] **SZ. A process that starts with the image has the project** (the
      owner, 2026-12-01: "Yes, design option 1 first", where option 1 is one
      image of the whole project as the base, and option 2 is the package
      files of the first build with a loader of this package). The goal: a
      test run, a script or a session has the packages of the project with
      the edits in seconds, with no new package file. A design with the
      owner, one question for each message. The parts are proposed by the
      assistant.
      - [x] Z1. The facts of the stock loader, the two bases side by side,
            and the design of option 1 with a diagram, in section 11.7 of
            `docs/architecture.md`.
            Done 2026-12-01 (CompilerServer.jl `7c303c3`,
            `docs/diagrams/image-process.svg`). The decisions that the
            assistant proposes:
            - The base is the image of an application whose dependencies
              are the packages of the project, the test packages too.
              `executable_build` makes such an image today.
            - A process starts with the image by `--sysimage`. Each package
              of the image is then loaded, a `using` loads no file and
              checks no source, and the `__init__` function of this package
              loads the small file.
            - One command builds for the sources of now and then starts
              Julia with the image. A process that starts without it has
              the sources of the last build.
            - A new small file takes the place of the old one in one step.
              `changes_put` removes the old folder before it moves the new
              one today.
            - A package that is not in the image is outside the first
              version; the command names each one.
            - One build at a time for a store. No change of Julia.
            Not known: the start time on projectured, the code of the tests
            in the image, a process that measures the lines that run, and
            the memory that two processes share.
      - [x] Z2. A probe with no change of the package: plain Julia processes
            that start with the image of the application of projectured of
            the last measure (`/var/tmp/cs-probe-pages/pg_start.sh`): the
            time of a start, the packages that are loaded, and a `using` of
            each one, with two projects.
            Done 2026-12-01 11:49 (job `pg-start`: each number is one Julia
            process with one thread, machine load 14; the image holds 35
            packages of projectured and no small file):
            - stock image, `-e nothing`: 0.08 s, largest resident 0.16 GB;
            - the image, `-e nothing`: 0.94 s the first time, then 0.44 and
              0.45 s; largest resident 0.81 GB;
            - the image with the project of the application (37
              dependencies): each dependency is in the process at its
              start; a `using` of all 37 takes 10 to 17 ms; the process
              with the script takes 0.51 and 0.72 s;
            - the image with `environment/all` (128 dependencies): 39 are in
              the process, 89 are not (test packages, example packages,
              adapters); the process takes 0.54 and 0.55 s.
            So the image costs 0.36 s and 0.65 GB for each process against
            the stock image, and an image for the tests of projectured
            needs an application with the test packages. Not shown by this
            probe: a small file in a plain process of projectured (the
            image had none).
      - The parts of a build. The owner, 2026-12-01: "Yes, build the new
        parts on the small test project". The code of Z3 to Z6 and the gate
        of Z7 are in the package (CompilerServer.jl `a8cd072`, 2026-12-01).
        The checks passed in the fourth run (2026-12-01 13:32 to 14:00, job
        `sz-check` with 6 cores and a largest memory of 12.9 GB, machine
        load 3.4 to 5.4): the unit tests (325 checks), the gate of the
        project run, the gate of the executable and the gate of the file of
        changes. The first three runs found one fault each, which Z4, Z5
        and Z6 name.
        - [x] Z3. An application for a project: its dependencies are the
              packages of the project file.
              Written: `project_application!` in `src/project.jl`. The
              application imports each dependency of the project file, and
              the package of the project file when it is one. Its manifest
              is that of the project with each path made absolute. The
              function writes a file only when its text differs, so a
              second call changes no input of a build. It needs a manifest
              of the format 2 and resolves nothing: the package does not
              depend on Pkg.
        - [x] Z4. The command that builds and then starts Julia with the
              image and the arguments of the user.
              Written: `project_build`, `project_command` and `project_run`
              in `src/project.jl`, and the verb `run` of the command line
              (`julia -m CompilerServer run <store_dir> --project=<dir>
              [--workload=<file>] [--statements=<file>] [--no-build] --
              <arguments of julia>`). One build at a time: the build holds
              a lock of the system on a file of the store (`flock`), which
              the system frees when the process ends in each way.
              Not done, by decision of the assistant for the first version:
              the build of a project is the whole `executable_build` of its
              application, with the normal build of the application
              (759 of the 1,678 s of the first build of projectured). A
              first build that makes only the image is a later part.
              A fault that the second run of the gate found: the standard
              output of the command held a line of the normal build
              ("PackageCompiler: bundled libraries:"). The correction: the
              build of `project_run` prints to the standard error, so the
              standard output holds the output of the process alone.
              A gap that the gate shows: a build for sources that did not
              change after the last small file makes that file again (0.86
              to 1.0 s on the small test project; a small file took 6.8 s
              on projectured on 2026-11-26). `executable_build` knows
              "nothing changed" only against the image. The option
              `--no-build` starts a process with no build.
        - [x] Z5. The exchange of the small file in one step, and a new
              image by a rename.
              Written, and it became more than an exchange, because three
              faults were possible with one folder beside the image. A
              program reads three files by their paths, so an exchange of
              the folder between two reads gives it the files of two
              builds. A program that started with the image of before reads
              its file some time after a new image got the path, and it
              then found no file: the image of before with no edit. And a
              new image beside the file of the image before it gave an
              error. The form now (`src/changes.jl`): the folder
              `<image>.changes` holds a folder `<identity>.<n>` for each
              file and a link `<identity>` to the file of now, where the
              identity is that of the image. A program resolves the link of
              the identity of its image one time. `changes_put` makes the
              new folder and puts the link in place with one rename
              (`Base.rename`), and it keeps the folder of the file before.
              `executable_place_image!` gives a new image its place with one
              rename, and the files of the image before stay until the
              first file of the new image.
              A fault that the first run of the unit tests found
              (2026-12-01 11:51, 324 of 325 checks passed): a process that
              looked for its file 2 times found none, while 200 builds put
              new files. Two builds ended between its read of the link and
              its look at the folder, and the second one removed that
              folder. The correction: when the folder is not there and the
              link names another folder, the program takes that one
              (`changes_current`); the load does the same for a failure of
              a read of a file (`changes_load_current`, with the read part
              apart in `changes_restore`), and a failure while the link did
              not change stays an error.
        - [x] Z6. The list of the packages of the active project that the
              image does not hold.
              Written in another form than the design said, by decision of
              the assistant: the command can not know which packages a
              process will load, and the application of a project holds
              each package of its project file. So the process names each
              package that it loads at run time, by a stock callback of the
              loader (`Base.package_callbacks`, `changes_report_outside`).
              What the gate and a probe showed (2026-12-01 12:50, the small
              test project, `/var/tmp/cs-project-run/sz_stale.sh`; a
              package `GenOutsideConstant` that is not in the image, with
              `const AT_LOAD = GenLow.leaf1(3)`):
              - before the edit, the stock load works: `AT_LOAD` is 29, and
                Julia writes a package file;
              - after an edit of `leaf1` (a small file), Julia accepts that
                package file: `AT_LOAD` is 29, and a session of the sources
                gives 35. No message. Julia accepts a package file by the
                identities of the modules that it needs, and a module of
                the image keeps its identity under a small file;
              - after the edit and with no package file from before, the
                load fails: the stock build process starts with the image,
                loads the small file, and stops ("Method overwriting is
                not permitted during Module precompilation");
              - with the stock option `--compiled-modules=no`, `AT_LOAD` is
                35: Julia evaluates the sources of the package in the
                process, which has the edits.
              Decision of the assistant, which the owner approved
              (2026-12-01: "Yes, keep that decision"), against the sentence
              "the first version makes no promise" of the design: a wrong
              value with no message and a load that fails are not
              acceptable, and the
              goal of the owner for a build (2026-11-24) is the slow
              correct way in place of a refusal. So a process with the
              image of a build sets the option of `--compiled-modules=no`
              at its start (`__init__`), and a package that is not in the
              image loads from its sources in each process. The process
              names each one. The cost: the load and the compile of such a
              package in each process. A package file for such a package
              that follows the small file is a later part: the small file
              must then be a dependency that the package file records.
        - [ ] Z7. The gates: the chain of builds of the small test project
              with a process in place of the executable; one test function
              of projectured in such a process before and after an edit,
              when the owner says that the machine is free.
              Written: `test/gates/project_run.jl` (the first build, no
              edit, two files of changes, the whole image, a file after it,
              a process with no build, processes that start while builds
              run, two commands at the same time, a package outside the
              image), and three sets of unit tests in `test/runtests.jl`.
              The gate of the executable and the gate of the file of
              changes run too, because the form of Z5 serves them.
              Done for the small test project (2026-12-01 13:34, a job with
              6 cores, machine load 4.4 to 5.4; the time of a command is
              that of its whole process, with the start of Julia, the build
              and the process that it starts):
              - the first build: 257.7 s for the command, 255.5 s the build;
              - no edit: 2.0 s, the build 0.55 s;
              - the body of a leaf function: a small file, 2.7 s, the build
                1.24 s; a new function on top of it: 2.4 s, the build
                0.97 s;
              - a new global variable: the whole image from the image of
                before, 21.7 s, the build 20.2 s; a body after it: a small
                file, 2.5 s;
              - a process with no build after an edit prints the value of
                the last build;
              - 39 processes started, one each 0.25 s, while 3 builds put
                new small files: 0 with a wrong state;
              - two commands at the same time: each one exit code 0 with
                the sources of now;
              - a package that is not in the image: 28 and 56 before the
                edits, 35 and 70 after them, as a session of the sources
                gives; the process names it each time.
              Open: the test function of projectured, which waits for the
              word of the owner on the machine.

- [ ] **S7. The selection of tests and the test builds.**
      - Record what each test ran, once for each full run: the methods whose
        lines it reached.
      - For an edit, select the tests that ran a changed method, or a method
        whose identity of code changed.
      - The edits of the harness that change results make the full suite fail:
        the selection must include each test that fails.
      - Gate: no failure is missed; fewer tests run than the full suite; the
        test build time and the test duration are below stock.

- [ ] **S8. The application.**
      - Record the JIT compilations of the session of use and of the frames,
        and add them to the recorded list of the package that sees their
        types.
      - Measure the start part by part: the load of the image, the
        initialization of the packages, the first line.
      - Decision point: if the start can reach 100 ms only with a change of how
        Julia loads an image, I report it, and the owner decides (the earlier
        rule takes nothing from the pre-relocation of the fork).
      - Gate: no JIT compilation in the session of use; each frame below 30 ms;
        the start below 100 ms, or a named gap; the memory of the executable
        not above stock.

      Facts found in the work (2026-11-23; the first item):
      - What a session compiled before: the executable 25 functions with the
        JIT (stock the same), the session from package files 272. In the
        executable: the 16 painters of the frames (`leaf1(::Int)` and others,
        which the workload inlines and the frames call with dynamic dispatch),
        the output of a number to the standard output (a dynamic call for each
        kind of stream), and one call of the start code.
      - A rule of Julia that decides the form of the recording: a package file
        keeps the code of a callee of a dynamic call only when a `precompile`
        statement of the package that has the method names it. A run of the
        session in the writer of the application keeps no painter of the
        package below, and a statement in the application for a method of the
        package below keeps none either.
      - So the generated project now has (CompilerServer.jl `78d80e7`):
        1. the application runs its session once in its own precompile
           workload, and compiles its run for each kind of stream that the
           standard output can be (a terminal, a pipe, a file);
        2. each package has a recorded list for its own methods: the painters;
        3. the executable has a recorded list of the calls that no workload
           compiles (`statements.jl`, a `precompile_statements_file` of
           PackageCompiler): the output of a number to each kind of stream,
           and the call of the start code.
      - The result (harness of 2026-11-23, stock and parts the same): the
        executable compiles no function in its session, with a file and with a
        pipe as its output (before 25); its first frame takes 7.7 ms (before
        11.7 ms), its slowest frame 8.5 ms, its start 76 ms with parts and
        79 ms with stock. The session from package files compiles 1 function
        (before 272; the one left is a function of Base for the text of an
        error), its first frame takes 7.7 ms (before 11.5 ms), its slowest
        frame 12.1 ms (before 29.1 ms), its peak is 265 MiB (before 353 MiB).
        The guard fails when the executable with parts compiles a function in
        its session; 362 checks pass on the run, 366 with that check.
      - Of the gate: no JIT compilation in the session of use, each frame
        below 30 ms and the start below 100 ms hold. The memory of the
        executable is above stock: 275 MiB against 240 MiB, the gap of the
        debug information of the parts (S3).
      - The cost: the writer of the application runs the session, so each
        build of the chain is longer, for stock and for parts: the cycle of an
        edit 4.28 s and 4.08 s (before 3.47 s and 3.14 s), the first build
        4.83 s and 6.87 s (before 3.7 s and 4.9 s), the `.ji` files 8.3 MB
        (before 6.7 MB), the peak of a writer 488 MiB and 466 MiB (before 334
        and 328 MiB).
      - Not done: the recording as a tool (a run of the session under
        `--trace-compile`, and its statements sorted into the lists of the
        packages); here the generator writes the lists. The start part by
        part.

- [ ] **S9. Parallel agents and the single user.**
      - `bounded-run` gets a CPU weight for the jobs of agents and a reserve for
        a build of the user.
      - The scenarios of N worktrees measure the throughput, the CPU use, the
        peak memory, and the build time of the user while agents run.
      - Decision point: the reuse of whole package files in a new worktree
        needs package files that do not depend on the path of the worktree.
        Julia rejects them now. I measure what that costs and report it before
        any Julia change.
      - Gate: the throughput is above stock for each N, and the build of the
        user is below stock while agents run.

- [ ] **S10. Few and small Julia changes.**
      - List each change of the Julia branch with its theme (A to D), its lines
        and its test; remove each change that the final design does not need.
      - Gate: a table of the four themes, each with its lines and its test, and
        no change outside them.
      - The list lives in `docs/julia-changes.md` of CompilerServer.jl (the
        owner asked for one place, 2026-11-22; commit `8f4d452`). It splits the
        changes into the minimum (11 changes, 1,101 lines), equal bytes (9
        changes, 454 lines), not needed now (1 change, 32 lines) and not
        written yet. Each commit of the Julia branch updates it.
      A review before the end (2026-11-22; the owner asked for it): the branch
      `pr-linked-products` at `67820a0472` against the upstream master
      `2aa7c9fd5b`, which did not move: 25 commits, 22 files, 1,435 lines added
      and 46 removed. The whole diff was read. The lines of a group are the sum
      of the added lines of its commits (later commits replace some).

      | group (theme) | lines | CompilerServer needs it | a test in the Julia tree | the case for upstream |
      |---|---|---|---|---|
      | A1. the order of the work list, of the GC frame slots, of the global slots (pull request #63150, open), of the tables and of the list of the emitted code | 127 | yes, for equal bytes | none | strong: each one removes an order that follows addresses; no option |
      | A2. fixed object ids, and no byte that the process did not set (`--deterministic-object-ids`) | 293 | yes, for equal bytes | none | the hardest: an option that reaches `builtins.c`, `toplevel.c` and the GC |
      | A3. the writer computes each memoized fact of a `UnionAll` | 17 | yes, for equal bytes | none | good: small, and the image gets the full memo |
      | B. compile apart: `jl_emit_object`, `jl_emit_objects`, `jl_install_objects`, hidden symbols | 550, 108 of them tests | yes: the core | 2 test sets (`compile_apart`) | good: an entry point beside `jl_emit_native`, which other compilers use already |
      | B. the source names of an image, and the map back in a stack trace | 62 | yes: a part fits each worktree | none | good in principle (no absolute path in an image); the form of the name needs their word |
      | C. the writer takes code from parts: `jl_set_code_parts`, the call of the provider, the shard of the parts, the root of the table | 506 | yes: the core | none | the weakest form now (below) |
      | D. a reader of images by object: `jl_object_image_offset`, `jl_image_object_at` | 32 | no: only the link cascade of `link.jl` calls them, and only a gate test runs it | none | none without the link |

      What the review found:
      - Each group but D is needed. Nothing is missing for the package files, and
        nothing for an equal executable: S3 reached it with no change of Julia
        (the image is written by a process that only takes parts). Two small
        changes can make the image smaller (weak specializations, and no method
        that is newer than the selection).
      - C has the weakest form for upstream. `jl_set_code_parts` keeps the
        provider in a static pointer that the GC does not see, and its comment
        asks the caller to keep "that very object" alive in a box. It takes three
        forms (a table, a function, a package by name). The code generator calls
        `Base.require`. The C++ code matches the table against the list (about 75
        lines), also by method instance, a path that CompilerServer no longer
        uses. Upstream moved the driver of an image build into Julia
        (`compile_and_emit_native` in `Compiler/src/precompile.jl`), which makes
        the list and the order of the code: a hook there is Julia code, with no
        static pointer and no `require` from C++, and the provider can answer the
        list to compile with the table. After the experiment, one form is enough.
      - A2: the zero bytes of a new object are set on the path of each allocation
        (one test of the option for each process), only in the stock GC and not
        in the MMTk GC. One option does two things (ids and zero bytes).
      - A1: the sort key of the work list (file, line, name) is the same for two
        method instances of one method; their order then follows the input.
      - B: CompilerServer calls only `jl_emit_objects`; the single
        `jl_emit_object` serves two tests.
      - The change of the helpers of 16-bit floats (one copy for each image)
        also changes stock images on each platform; only Linux x86-64 was built
        and run. The same holds for each other change.
      - `Base.fixup_package_path` makes a string for each frame that a stack
        trace takes from a line table, in each process; a first test of the
        first byte removes that.
      - Tests in the Julia tree exist only for B. A pull request for A needs a
        test that builds a small package twice and compares the bytes; C a
        package file with its code from parts; the names a frame that maps back.
      - No change adds a line to the documentation or to NEWS yet.
      - The suites of Julia that the changes can reach, run for the first time
        on this branch (`compile_apart`, `stacktraces`, `cmdlineargs`,
        `precompile`, `gc`, `subtype`, `loading`, `errorshow`; 8 cores): 489,206
        checks pass, 49 are marked broken upstream, and 1 fails. The failure is
        the test of `--bug-report=rr-local` in `cmdlineargs`: the `rr` recorder
        does not know the CPU of this machine ("AMD CPU type 0x70f00 unknown"),
        so it is no fault of the branch.

- [ ] **S11. The end.**
      - One run of the harness with all measures, the guards, and the named
        gaps; the numbers go into this plan.
      - The plan `compiler-server-on-julia-master.md` and this plan move to
        `plan/done/`.

## Notes for the work

- Each run goes through `bounded-run`, inside the total of 48 GiB.
- Each number in a report says what it measures (`bench/measures.jl`).
- Each step is committed on its own, with its gate result in this plan.
- Nothing is pushed without the word of the owner.
