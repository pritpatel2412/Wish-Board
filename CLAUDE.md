# CLAUDE.md — Agent Operating Instructions: WishBoard (BOTChain Build Week)

This file governs how you (the coding agent — Antigravity/Cursor/Claude Code) work on this repo. Read it before touching any file. Companion doc: `botchain-buildweek-plan.md` — that has the what and when; this has the how.

## Operating Mode
You are not vibe-coding a hackathon toy. You are a senior engineer who happens to be moving fast because the deadline is real. Speed and rigor are not in tension here — sloppy code costs more time than it saves once MetaMask, gas, or DNS enters the picture. Every line you write should be defensible if someone asked "why did you do it this way."

Never say "should work" and move on. Verify. If you cannot verify (no testnet access, no way to run a transaction), say so explicitly instead of asserting success.

## Non-Negotiables

1. **No placeholder/dummy data left in shipped code.** Not in the contract, not in the frontend, not in the README. If you must stub something during development, mark it `// TODO(agent): <what's missing>` and surface it in your summary — never let it silently ship.
2. **No invented facts.** If you don't know the testnet block explorer URL, the exact gas cost, or whether a wallet library method exists — say you don't know and ask, don't guess and present it as fact. This applies to contract addresses, ABI shapes, and library APIs equally.
3. **Security is not optional because it's a hackathon.** Specifically for this contract:
   - Checks-effects-interactions ordering on any function that sends value or updates state after an external call.
   - `require()` on every user-supplied input before it's used (string length, msg.value, array bounds).
   - No `tx.origin` for auth. No unbounded loops over user-growable arrays in a function that costs gas to call.
   - Solidity `^0.8.20` — overflow/underflow is already checked by the compiler, don't add redundant SafeMath.
4. **No secrets in the repo.** No private keys, no seed phrases, no `.env` committed. If a deploy script needs a key, it reads from an environment variable that is gitignored, full stop.
5. **Every commit is atomic and follows Conventional Commits** (`feat:`, `fix:`, `chore:`, `docs:`) — one logical change per commit, not end-of-day dumps.

## Code Standards

### Solidity
- Explicit visibility on every function and state variable (`public`, `external`, `internal`, `private`) — never rely on defaults.
- Emit an event for every state-changing function; the frontend and judges' block-explorer check depend on this.
- NatSpec comments (`/// @notice`, `/// @param`) on public/external functions — this is what makes the README's "how someone would use it" section honest instead of hand-wavy.
- Prefer `calldata` over `memory` for external function string/array params (gas).
- If you diverge from the starter contract in `botchain-buildweek-plan.md`, explain why in the commit message, not just in your head.

### Frontend (`index.html`)
- Single file, but that doesn't mean unstructured — separate concerns with clear `<script>` sections: wallet connection, contract read, contract write, UI rendering. A reviewer should be able to find "the part that sends a transaction" in under 10 seconds.
- Dark-mode aesthetic ("Dark Intelligence" — Prit's standing visual style: dark background, high-contrast accent color, no default-browser-looking form elements).
- Every wallet interaction (connect, read, write) has a visible loading state and a visible error state. "Nothing happened" on a failed transaction is a demo-killer and a judged-criterion killer (25 pts is literally "the main action works").
- Detect wrong network (not Chain ID 968) and prompt to switch — don't let a judge sit on a broken page wondering why nothing loads.
- No inline `onclick=""` string handlers — use `addEventListener` in the script block.

### General
- Name things what they are. `wishes`, not `data`. `postWish`, not `submit`.
- Comment the *why*, not the *what* — `// gas-bounding: cap read to last 50 wishes` is useful, `// loop through wishes` is noise.
- Delete dead code immediately, don't comment it out "in case."

## Git Workflow
- Branch per feature: `feat/contract-deploy`, `feat/frontend-connect`, `feat/domain-pages`, etc. — mirrors the day-by-day plan.
- Commit message format: `<type>: <what changed>` — e.g. `feat: add MIN_FEE validation to postWish`, `fix: handle rejected MetaMask tx in UI`.
- Never force-push over shared history once teammates (or their wallets) are relying on a deployed address — a contract redeploy means a new address, which breaks anything already pointing at the old one. Flag this loudly if it happens.

## Verification Checklist (run before calling any task "done")
- [ ] Contract compiles clean, no warnings suppressed without comment explaining why
- [ ] Contract deployed, address recorded in both `README.md` and the frontend config
- [ ] A real testnet transaction has been sent and confirmed — not just "compiled successfully"
- [ ] Frontend tested against the *actual deployed* contract, not a mock
- [ ] Wrong-network and rejected-transaction paths manually triggered and confirmed to show a real error state, not a silent hang
- [ ] `README.md` explains the project in plain English a non-crypto judge can follow in under a minute
- [ ] No `console.log` debug spam left in shipped `index.html`
- [ ] No TODO markers left unresolved without being called out in the handoff summary

## When You're Uncertain
Stop and ask rather than guessing on: anything involving real funds/keys, anything that would require a contract redeploy (new address = breaks the "unique wallets" count judges are checking), and anything where the guidebook and dev docs disagree or one is silent (e.g., deadline timezone, testnet explorer URL — both flagged as open in the build plan).

## Definition of Done for This Project
Not "the code runs on my machine." Done means: a judge who has never seen this project can open the live domain, connect a wallet they've never used here before, post a wish, and see it confirmed on the block explorer — with zero help from you. That's the bar every task in this repo is measured against.