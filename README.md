# Wish Board (BOT Chain Hackathon)

Wish Board is a decentralized, immutable social application built on **BOT Chain Testnet** (Chain ID: `968`). Users can connect their EVM wallet (MetaMask) and record their dreams, milestone goals, or wishes permanently on the blockchain by paying a small network fee.

---

## 🌟 Features

*   **Immutable On-Chain Wish Recording:** Every wish is stored in smart contract state and emitted via indexed EVM events.
*   **Web3 Integration:** Full MetaMask integration supporting network auto-detection, seamless chain switching, and real-time transaction tracking.
*   **Optimized Batch Reads:** Built-in `getWishes` pagination function for fast, low-latency, newest-first rendering without RPC bottlenecks.
*   **"Dark Intelligence" Aesthetic:** Responsive UI crafted with modern typography, glassmorphism, dynamic character limits (280 chars), and live toast notifications.

---

## ⚙️ Smart Contract Specifications

*   **Contract File:** [`WishBoard.sol`](file:///c:/Users/Dell/OneDrive/Desktop/All%20Projects/Wish%20Board/WishBoard.sol)
*   **Solidity Version:** `^0.8.20`
*   **Minimum Fee:** `0.001 tBOT` (`0.001 ether`)
*   **Max Message Length:** 280 characters
*   **Deployed Address:** `Pending Deployment` *(Update after Remix deployment)*
*   **Block Explorer:** [https://scan.bohr.life/](https://scan.bohr.life/)

### Main Functions

| Function | Type | Description |
| :--- | :--- | :--- |
| `postWish(string _message)` | `payable` | Records a new wish on-chain. Requires `msg.value >= 0.001 ether`. |
| `getWishCount()` | `view` | Returns the total count of wishes recorded. |
| `getWishes(offset, limit, reverse)` | `view` | Returns a paginated slice of wishes (supports newest-first sorting). |
| `getWish(index)` | `view` | Returns single wish details (`author`, `message`, `timestamp`). |
| `withdraw()` | `external` | Allows the contract owner to withdraw collected fees. |

---

## 🌐 Network Details (MetaMask Setup)

To test or interact with Wish Board, configure MetaMask with the following parameters:

*   **Network Name:** BOT Chain Testnet
*   **RPC URL:** `https://rpc.bohr.life`
*   **Chain ID:** `968` (Hex: `0x3C8`)
*   **Currency Symbol:** `tBOT`
*   **Block Explorer URL:** `https://scan.bohr.life/`
*   **Testnet Faucet:** Claim `tBOT` via the official BOT Chain Discord bot.

---

## 🚀 How to Run Locally

1. Clone the repository:
   ```bash
   git clone https://github.com/pritpatel2412/Wish-Board.git
   cd Wish-Board
   ```
2. Serve `index.html` using any local HTTP server (or double-click `index.html` to open directly in Google Chrome with MetaMask extension installed).
3. Connect your wallet, ensure you're on BOT Chain Testnet, and submit a wish!

---

## 📄 License
This project is licensed under the [MIT License](LICENSE).
