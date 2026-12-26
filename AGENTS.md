# AGENTS.md

Guidance for coding agents working in  (GitHub profile + related assets).

## Workspace
- Primary path: 
- Related infra: 

## Agent shell policy (local macOS)

Login shell stays **Fish**. Coding agents must not evaluate Fish syntax.

### Required command pattern
## main...origin/main
?? .agents/
?? .claude/
?? .cursor/
?? .github/github-app.yml
?? .trunk/
?? .vscode/
?? .windsurf/
## main...origin/main
?? .agents/
?? .claude/
?? .cursor/
?? .github/github-app.yml
?? .trunk/
?? .vscode/
?? .windsurf/

### Session start
=== agent-term-doctor ===
log: /Users/speedybee/.local/state/agent-term-doctor/session-20260804T184629Z-28345.log
PASS  found agent-zsh -> /Users/speedybee/bin/agent-zsh
PASS  found agent-bash -> /Users/speedybee/bin/agent-bash
login_shell=unknown
WARN  could not read login shell
parent_comm=/bin/sh
PASS  agent-zsh workspace cd ok
PASS  agent-zsh unbuffered + pager hardened
PASS  agent-zsh stdout captured
PASS  agent-zsh stderr emitted
PASS  agent-bash workspace cd ok
PASS  agent-bash unbuffered + pager hardened
PASS  agent-bash stdout captured
PASS  agent-bash stderr emitted
PASS  agent-bash rc loaded on -c
burst agent-zsh 12/12
PASS  agent-zsh burst reliable
burst agent-bash 12/12
PASS  agent-bash burst reliable
PASS  git --no-pager returns output (0927973 fix: neutralize middle-dot in langs card alt text)
stdin_tty=no
stdout_tty=no
stderr_tty=no
----
INTERPRETATION
- PASS launchers + swallowed output later => suspect agent terminal tool/PTY, not shell rc
- Agents do NOT auto-switch from Fish; point them at agent-zsh or agent-bash
- Prefer: agent-zsh -c ...   fallback: agent-bash -c ...
----
summary warnings=1 failures=0
status=warn exit=1
latest=/Users/speedybee/.local/state/agent-term-doctor/latest.log
=== agent-term-doctor ===
log: /Users/speedybee/.local/state/agent-term-doctor/session-20260804T184630Z-28518.log
PASS  found agent-zsh -> /Users/speedybee/bin/agent-zsh
PASS  found agent-bash -> /Users/speedybee/bin/agent-bash
login_shell=unknown
WARN  could not read login shell
parent_comm=/bin/bash
NOTE  parent looks POSIX (/bin/bash)
PASS  agent-zsh workspace cd ok
PASS  agent-zsh unbuffered + pager hardened
PASS  agent-zsh stdout captured
PASS  agent-zsh stderr emitted
PASS  agent-bash workspace cd ok
PASS  agent-bash unbuffered + pager hardened
PASS  agent-bash stdout captured
PASS  agent-bash stderr emitted
PASS  agent-bash rc loaded on -c
burst agent-zsh 12/12
PASS  agent-zsh burst reliable
burst agent-bash 12/12
PASS  agent-bash burst reliable
PASS  git --no-pager returns output (0927973 fix: neutralize middle-dot in langs card alt text)
stdin_tty=no
stdout_tty=no
stderr_tty=no
----
INTERPRETATION
- PASS launchers + swallowed output later => suspect agent terminal tool/PTY, not shell rc
- Agents do NOT auto-switch from Fish; point them at agent-zsh or agent-bash
- Prefer: agent-zsh -c ...   fallback: agent-bash -c ...
----
summary warnings=1 failures=0
status=warn exit=1
latest=/Users/speedybee/.local/state/agent-term-doctor/latest.log

### Do not
- Change the macOS login shell away from Fish
- Run interactive editors ([m[m[0m[H[2J[2;1H[1m[34m~                                                                               [3;1H~                                                                               [4;1H~                                                                               [5;1H~                                                                               [6;1H~                                                                               [7;1H~                                                                               [8;1H~                                                                               [9;1H~                                                                               [10;1H~                                                                               [11;1H~                                                                               [12;1H~                                                                               [13;1H~                                                                               [14;1H~                                                                               [15;1H~                                                                               [16;1H~                                                                               [17;1H~                                                                               [18;1H~                                                                               [19;1H~                                                                               [20;1H~                                                                               [21;1H~                                                                               [22;1H~                                                                               [23;1H~                                                                               [0m[7;32HVIM - Vi IMproved[9;33Hversion 9.1.1752[10;29Hby Bram Moolenaar et al.[11;19HVim is open source and freely distributable[13;29HSponsor Vim development![14;18Htype  :help sponsor[34m<Enter>[0m    for information [16;18Htype  :q[34m<Enter>[0m               to exit         [17;18Htype  :help[34m<Enter>[0m  or  [34m<F1>[0m  for on-line help[18;18Htype  :help version9[34m<Enter>[0m   for version info[1;1H[24;1HVim: Error reading input, exiting...
Vim: Finished.
[24;1H, ) in agent shells
- Assume  is the repo (agents often start in  or )
- Source Fish config, Fish functions, or Fish-only PATH helpers

### Environment guarantees from agent-zsh / agent-bash
- 
-  / 
- Clean Homebrew +  PATH
- Auto-cd to  when launched from  or 
-  recommended in IDE automation env to avoid 1Password GUI prompts

Details:

<!-- gitnexus:start -->
## GitNexus — Code Intelligence

This project is indexed by GitNexus as **abhimehro** (258 symbols, 430 relationships, 23 execution flows).

> Index stale? Run `node .gitnexus/run.cjs analyze --index-only`. No runner? `npx`, `bunx`, or `pnpm dlx`: `bunx gitnexus@latest analyze` (#1939).
> Check staleness.status and branch/lastCommit when present. Re-index only if behind or diverged.
> MCP `<repo>`: match the intended repo via active server `list_repos` (local absolute path; Hub `owner/repo@branch` or ID). Local MCP/CLI only: scope and merge-base examples. Hub `detect_changes({changed_files: ["src/file.ts"], repo: "<repo>"})` uses listed files, not a Git diff.

### Always Do

- **MUST run impact before code/config/test edits.** Use `impact({target: "symbolName", direction: "upstream", repo: "<repo>"})` or `node .gitnexus/run.cjs impact "symbolName" --direction upstream --repo .`; report callers/processes/risk. Never substitute grep for graph analysis. Docs-only exempt.
- **MUST analyze changes before commit.** Run `detect_changes({scope: "all", repo: "<repo>"})` or `node .gitnexus/run.cjs detect-changes --scope all --repo .`. `partial: true` or `truncated: true` means incomplete; rerun even if zero. For regression review, fetch target branch "main" from its remote; compute its merge base with the reviewed HEAD and pass that SHA to `detect_changes({scope: "compare", base_ref: "<merge-base SHA>", repo: "<repo>"})` or `node .gitnexus/run.cjs detect-changes --scope compare --base-ref "<merge-base SHA>" --repo .`.
- MUST warn on HIGH/CRITICAL `risk` pre-edit; never use `riskSharedAxes` to waive a HIGH/CRITICAL `risk` warning. MCP File omits axes; Graph-RAG expands File.
- **MUST treat `risk: UNKNOWN` as unresolved, not as low.** The index may miss plain-object property access, dynamic dispatch, or cross-language calls. Read `impact`'s `riskNote` and confirm with text search before edits/deletes; zero alone is inconclusive.
- **MUST use `query({search_query: "concept", repo: "<repo>"})` for concepts/flows, `context({name: "symbolName", repo: "<repo>"})` for a named symbol, or `impact` for blast radius, on read-only callers, dependencies, imports, or execution flow.** Graph first; text search only for empty/`UNKNOWN`/literals.
- `explain({target: "fileOrSymbol", repo: "<repo>"})` shows taint (source→sink; needs `analyze --pdg`).

### Never Do

- NEVER edit code/config/tests without MCP/CLI impact.
- NEVER ignore HIGH or CRITICAL risk warnings from impact analysis, and never read `UNKNOWN` as an all-clear: verify it by other means.
- NEVER rename symbols with find-and-replace — use `rename` with `dry_run: true`, review semantic spans and coverage, then apply with `dry_run: false` and its `plan_token`.
- NEVER commit before MCP/CLI graph change analysis.

### Resources

| Resource | Use for |
| --- | --- |
| `gitnexus://repo/abhimehro/context` | Overview and index freshness |
| `gitnexus://repo/abhimehro/clusters` | All functional areas |
| `gitnexus://repo/abhimehro/processes` | All execution flows |
| `gitnexus://repo/abhimehro/process/{processName}` | Step-by-step execution trace |
| `gitnexus://repo/abhimehro/schema` | Graph schema for Cypher |

`gitnexus://repos`, `gitnexus://setup`, `gitnexus://repo/abhimehro/cluster/{clusterName}`, and group `contracts`/`status` URIs: see `gitnexus-guide`.

### CLI

| Task | Read this skill file |
| --- | --- |
| Understand architecture / "How does X work?" | `.claude/skills/gitnexus-exploring/SKILL.md` |
| Blast radius / "What breaks if I change X?" | `.claude/skills/gitnexus-impact-analysis/SKILL.md` |
| Trace bugs / "Why is X failing?" | `.claude/skills/gitnexus-debugging/SKILL.md` |
| Rename / extract / split / refactor | `.claude/skills/gitnexus-refactoring/SKILL.md` |
| Tools, resources, schema reference | `.claude/skills/gitnexus-guide/SKILL.md` |
| Index, status, clean, wiki CLI commands | `.claude/skills/gitnexus-cli/SKILL.md` |

<!-- gitnexus:end -->
