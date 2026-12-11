# EIP-712 — Typed Structured Data Hashing and Signing

A from-scratch implementation of **EIP-712 (Typed Structured Data Hashing and Signing)** in Solidity, exploring how Ethereum wallets sign structured messages off-chain and how smart contracts verify those signatures on-chain.

This project focuses on understanding the cryptographic workflow behind EIP-712, including domain separation, type hashing, struct hashing, digest generation, ECDSA signature verification, and replay protection.

## Overview

EIP-712 is an Ethereum standard that defines a structured and deterministic way to hash and sign data.

Instead of signing arbitrary messages, applications can define typed data containing explicit field names and data types.

This enables users to authorize actions through off-chain signatures without submitting a separate transaction for every authorization.

**Example use case:**

Alice signs an authorization allowing Bob to spend 100 tokens. Bob submits Alice's signature to a smart contract, which verifies the signature and processes the authorization.

## Core Concepts

### 1. Structured Data

Defines the information that needs to be signed.

### 2. Type Hash

Identifies the exact structure of the message, including its struct name, field names, field types, and ordering.

### 3. Struct Hash

Combines the type hash with the encoded message values.

### 4. Domain Separator

Identifies the signing domain and provides separation between applications, versions, blockchain networks, and verifying contracts.

Domain fields used in this project:

- `name` — Application name.
- `version` — Signing-domain version.
- `chainId` — Blockchain network identifier.
- `verifyingContract` — Contract responsible for signature verification.

### 5. Final EIP-712 Digest

Combines the domain separator and struct hash using the EIP-712 prefix.

```solidity
bytes32 digest = keccak256(
    abi.encodePacked(
        "\x19\x01",
        domainSeparator,
        structHash
    )
);
```

### 6. Signature Verification

Uses ECDSA signature recovery to identify the address that signed the digest.

```solidity
address signer = ecrecover(
    digest,
    v,
    r,
    s
);
```

The recovered signer is compared against the expected owner.

## Architecture

```text
Structured Authorization
          |
          v
      Type Hash
          |
          v
      Struct Hash
          |
          |
Domain Separator
          |
          v
      Final Digest
          |
          v
    ECDSA Signing
          |
          v
      Signature
       (v, r, s)
          |
          v
   Smart Contract
          |
          v
    ecrecover()
          |
          v
   Signer Validation
          |
          v
   Nonce Consumption
          |
          v
 Authorization Verified
```

## Security Mechanisms

| Mechanism | Purpose |
|---|---|
| Domain Separation | Prevents signatures from being valid across unintended signing domains |
| Chain ID | Protects against common cross-chain replay scenarios |
| Verifying Contract | Separates signatures across contracts |
| Nonce | Prevents reuse of consumed signatures |
| Deadline | Rejects expired authorizations |
| Signer Validation | Ensures the expected owner signed the message |

**Note:** EIP-712 defines hashing and signing, but replay protection and authorization logic must be implemented by the application.

## Technologies Used

- Solidity
- Foundry
- Ethereum Virtual Machine (EVM)
- Keccak-256
- ECDSA
- ethers.js
- OpenZeppelin (for future production-oriented improvements)

## Project Structure

```text
EIP712/
├── src/
│   └── EIP712Demo.sol
├── test/
│   └── EIP712Demo.t.sol
├── script/
├── lib/
├── foundry.toml
└── README.md
```

## Testing

This project uses Foundry to verify the EIP-712 implementation.

### Run the tests

```bash
forge build
forge test -vvv
```

### Independent Digest Verification

The Solidity-generated digest can be compared against ethers.js using:

```javascript
ethers.TypedDataEncoder.hash(
    domain,
    types,
    value
);
```

This helps verify compatibility between the smart contract implementation and the wallet signing standard.

## Learning Objectives

Through this project, the following concepts are explored:

- Understanding EIP-712 from its fundamentals.
- Implementing domain separation manually.
- Understanding ABI encoding and Keccak-256 hashing.
- Understanding ECDSA signatures.
- Working with `ecrecover`.
- Implementing nonce-based replay protection.
- Understanding off-chain signing and on-chain verification.
- Writing Foundry unit tests for cryptographic functionality.

## Future Improvements

- Replace raw `ecrecover` with OpenZeppelin's ECDSA library.
- Implement ERC-1271 contract wallet signature validation.
- Integrate EIP-2612 (ERC-20 Permit).
- Add signature malleability tests.
- Add fuzz and invariant testing.
- Explore nested structs and dynamic typed data.
- Implement a complete gasless authorization workflow.

## References

- [EIP-712 — Official Specification](https://eips.ethereum.org/EIPS/eip-712)
- [EIP-191 — Signed Data Standard](https://eips.ethereum.org/EIPS/eip-191)
- [EIP-2612 — Permit Extension for ERC-20](https://eips.ethereum.org/EIPS/eip-2612)
- [OpenZeppelin Cryptography Documentation](https://docs.openzeppelin.com/contracts/5.x/api/utils#cryptography)
- [Foundry Documentation](https://getfoundry.sh/)
- [ethers.js Documentation](https://docs.ethers.org/v6/)

## Disclaimer

This is an educational project developed to understand EIP-712 and signature verification mechanisms.

The implementation is intended for learning and experimentation, not direct production deployment. Production applications should use audited cryptographic libraries and comprehensive security testing.

---

**Learning by building. Understanding Ethereum signatures from the ground up.**