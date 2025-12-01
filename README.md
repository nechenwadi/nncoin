# nncoin

A simple Stacks smart contract project implemented with [Clarinet](https://github.com/hirosystems/clarinet).

This repository defines the `nncoin` fungible token contract, along with a Clarinet project skeleton you can use for local development, testing, and experimentation.

## Project structure

- `Clarinet.toml` – Clarinet project configuration
- `contracts/nncoin.clar` – main `nncoin` token smart contract
- `settings/` – Clarinet chain configuration files (Devnet/Testnet/Mainnet)
- `tests/` – TypeScript unit tests for the `nncoin` contract
- `.vscode/` – VS Code tasks and settings for Clarinet

## Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/getting-started/installation) `3.10.0` or newer installed and on your `$PATH`.
- Node.js (for running the generated TypeScript tests) — optional but recommended.

You already have Clarinet installed if this project was initialized successfully.

## Getting started

From the project root:

```bash path=null start=null
cd /home/anthony/Documents/GitHub/nncoin
clarinet check
```

This will type-check and analyze all contracts in `contracts/`.

## The `nncoin` contract

The `contracts/nncoin.clar` contract implements a basic fungible token with:

- Token metadata: name (`"nncoin"`), symbol (`"NNC"`), and decimals (`u6`).
- An optional configurable contract owner.
- A total supply counter.
- A balances map keyed by principal.
- Public functions to set the owner, mint tokens, and transfer tokens.
- Read-only functions to inspect balances, total supply, and metadata.

### Key entrypoints

- `set-owner (owner principal)` – Sets the contract owner **once**. Further calls return an error.
- `mint (recipient principal) (amount uint)` – Mints `amount` of `nncoin` to `recipient`. Only callable by the owner.
- `transfer (amount uint) (sender principal) (recipient principal)` – Transfers tokens from `sender` to `recipient`.
- `get-balance (who principal)` – Returns the token balance for `who`.
- `get-total-supply` – Returns the total supply of minted tokens.
- `get-name`, `get-symbol`, `get-decimals` – Return token metadata.

### Typical flow in a devnet

From the project root:

```bash path=null start=null
# 1. Check that the contract parses and passes analysis
clarinet check

# 2. (Optional) Run tests
npm install
npm test
```

You can also use the Clarinet REPL to interact with the contract directly:

```bash path=null start=null
clarinet console
```

Inside the console, you can evaluate expressions like:

```clarity path=null start=null
(contract-call? .nncoin get-name)
(contract-call? .nncoin get-total-supply)
```

## Running `clarinet check`

After making changes to `contracts/nncoin.clar`, run:

```bash path=null start=null
clarinet check
```

This will re-run the Clarity analyzer to ensure the contract is syntactically and semantically valid.
