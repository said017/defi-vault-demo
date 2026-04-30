# SimpleVault

A minimal ETH yield vault. Users deposit, accrue a balance, and withdraw
with a configurable withdrawal fee.

## Features

- Single-owner governance with a hard-cap on withdrawal fees (10%)
- Pausable deposits + withdrawals
- Checks-effects-interactions on the withdrawal path
- Fully event-instrumented

## Building

```bash
forge build
```

## Testing

```bash
forge test
```

## Deployment

Set up `.env` with `RPC_URL` and `PRIVATE_KEY`, then:

```bash
forge create src/SimpleVault.sol:SimpleVault \
  --rpc-url $RPC_URL --private-key $PRIVATE_KEY
```

## Continuous Security

Every PR is automatically audited by [Auditrons](https://github.com/said017/auditrons)
— a multi-agent AI security pipeline built on Google ADK + Gemini 2.5.
Findings appear as a comment on the PR within ~3 minutes of opening.
