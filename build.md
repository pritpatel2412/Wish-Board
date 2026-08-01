# BOTChain Build Week — Build Plan (Wish Board)

## Hackathon Facts (verified against dev-docs.botchain.ai + guidebook)
- Team size 1–3, free entry.
- Chain: BOT Chain, EVM-compatible (Remix/MetaMask/Truffle work with zero code changes).
  - Testnet — Chain ID **968**, RPC `https://rpc.bohr.life`, symbol `tBOT`.
  - Mainnet — Chain ID 677, RPC `https://rpc.botchain.ai` (not needed for this hackathon).
  - Block time ≈0.75s, avg fee ≈$0.06 — gas is not a real constraint here.
- Faucet: BOT Chain Discord bot only. **Will refuse to send if your wallet already holds ≥1 tBOT.**
- Explorer: mainnet is `scan.botchain.ai`. **Testnet explorer URL is not published in the public dev docs** — get it from the hackathon Discord/organizers before Build Day 1 and confirm it actually indexes chain 968. Treat as an open risk, not an assumption.
- Deploy via Remix IDE, Solidity `^0.8.20`.
- Frontend: one `index.html` is sufficient. Hosted on GitHub Pages, served from a **custom domain** ($1–$1.50, reimbursed after submission), connects via MetaMask.
- Submission = 4 items, ALL required or the project is not judged: contract address, live domain URL, GitHub repo (`.sol` + `README.md` in plain English), demo video (≤3 min, YouTube/Drive link).
- Deadline: Tue Aug 4, 2026, 11:59 PM — **timezone not stated in the guidebook, confirm with organizers.**
- Judging: contract deployed & working (30) · anyone can connect + main action works (25) · # unique wallets interacted (20) · use-case clarity/originality (15) · demo quality (10).
- Instant DQ conditions: frontend doesn't connect, only your own wallet ever interacted, no frontend at all, unmodified copy, late submission.

## Honest Feasibility Assessment
- Real build window is 4 days (Thu Jul 30–Sun Aug 2). Mon–Tue is buffer for wallet-collection, demo, and submission — not extra build time.
- This is a different stack from your usual work (CV/DL, WhatsApp bot feature specs) — Solidity + Remix + MetaMask is new tooling. Budget real friction time on Day 1 for environment issues (faucet caps, RPC hiccups, Remix quirks), separate from idea logic time.
- The contract itself is not the risk. The two things most likely to actually cost you points are (1) getting unique non-founder wallets to interact (20 pts, and a DQ condition if you fail completely) and (2) DNS propagation for the custom domain, which fails badly if attempted the night of the deadline.
- A simple idea that works end-to-end beats a more original one that's 80% done — the guidebook says this explicitly in its judging philosophy. Recommendation below optimizes for that.

## Recommended Idea: Wish Board (Social)
One payable function, no owner-gated logic, no vote-once mapping, no leaderboard math — smallest surface area for bugs, and "anyone can post" maps directly onto the 25-pt "anyone can connect and the main action works" criterion.

Alternative if you want more originality risk: **Community Poll** — needs a `mapping(address => bool) voted` and an options struct, still simple, costs roughly one extra day of frontend work to render options and results.

## MoSCoW

### Must Have (ship without these = unjudged or DQ'd)
- [ ] `WishBoard.sol` deployed on BOT Chain testnet, address saved
- [ ] `index.html`: connect MetaMask, read wishes, post a wish (payable tx)
- [ ] GitHub repo with `.sol` file + plain-English `README.md`
- [ ] Live custom domain resolving over HTTPS via GitHub Pages
- [ ] ≥3 unique non-founder wallets have posted a wish
- [ ] Demo video ≤3 min: connect → post wish → show tx on block explorer
- [ ] All 4 submission items in, 2+ hours before the deadline

### Should Have
- [ ] Wish list renders newest-first with a display limit (unbounded on-chain array will eventually make the read call slow/expensive to render)
- [ ] Character counter + minimum-fee shown in UI before the transaction
- [ ] Basic error handling: rejected tx, wrong network selected in MetaMask

### Could Have
- [ ] Pay-more-to-pin a wish
- [ ] On-chain wish counter displayed prominently
- [ ] Share-to-X button for a posted wish

### Won't Have (this cycle)
- Leaderboard, moderation/delete, off-chain database — immutability is the feature, not a bug to work around

## Day-by-Day

**Now – Jul 29 (prep only, not build):**
Install MetaMask → add BOT Chain Testnet (968 / `rpc.bohr.life` / tBOT) → join hackathon Discord, claim tBOT from faucet → get the testnet explorer URL from Discord and confirm it works → pick a domain registrar with $1–1.50 domains and read its GitHub Pages custom-domain DNS steps once → open Remix once so Day 1 isn't spent learning the UI.

**Thu Jul 30 — Build Day 1:**
Write, compile (0.8.20), deploy `WishBoard.sol` via Remix + Injected Provider–MetaMask. Save the contract address. Post one test wish, confirm it shows on the explorer.

**Fri Jul 31 — Build Day 2:**
Build `index.html` (ethers.js via CDN) — connect button, read wishes, post-wish form. Wire in real contract address + ABI. Test in Chrome against testnet.

**Sat Aug 1 — Build Day 3:**
Push repo to GitHub, enable Pages. Buy the domain and add it as a custom domain + DNS records **early in the day** — propagation can take hours. Write `README.md`.

**Sun Aug 2 — Build Day 4 / buffer:**
Confirm the domain resolves over HTTPS, fix whatever broke overnight. Start recruiting 3–5 people to connect their own wallets and post a wish.

**Mon Aug 3:**
Actively chase unique-wallet interactions — this is 20 pts and the #1 DQ risk, don't leave it passive. Record the demo video (connect → post → show tx on explorer), upload, get the link.

**Tue Aug 4 — Submission Day:**
Confirm the deadline timezone if you haven't already. Submit all 4 items with a real buffer before 11:59 PM, not at 11:58. Keep the domain purchase receipt for reimbursement.

## Contract — drop-in starter

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract WishBoard {
    struct Wish {
        address author;
        string message;
        uint256 timestamp;
    }

    Wish[] public wishes;
    uint256 public constant MIN_FEE = 0.001 ether; // in tBOT

    event WishPosted(address indexed author, string message, uint256 timestamp, uint256 index);

    function postWish(string calldata _message) external payable {
        require(msg.value >= MIN_FEE, "Insufficient fee");
        require(bytes(_message).length > 0 && bytes(_message).length <= 280, "Invalid length");
        wishes.push(Wish(msg.sender, _message, block.timestamp));
        emit WishPosted(msg.sender, _message, block.timestamp, wishes.length - 1);
    }

    function getWishCount() external view returns (uint256) {
        return wishes.length;
    }

    function getWish(uint256 index) external view returns (address, string memory, uint256) {
        Wish storage w = wishes[index];
        return (w.author, w.message, w.timestamp);
    }
}
```

## Open Risks to Resolve Before Thu
1. Deadline timezone — not stated in the guidebook, confirm.
2. Testnet block explorer URL — not in public dev docs, confirm via Discord and test it actually indexes chain 968.
3. Solo vs. team — a 2–3 person team splits the unique-wallet-recruiting and demo-video load; if going solo, start recruiting Sunday, not Monday.