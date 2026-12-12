// SPDX-License-Identifier: MIT
pragma solidity ^0.8.5;

contract EIP712Demo {
    struct EIP712Message {
        address owner;
        address spender;
        uint256 amount;
        uint256 nonce;
        uint256 deadline;
    }

    event AuthorizationVerified(address indexed owner, address indexed spender, uint256 amount);

    error SignatureExpired();
    error InvalidNonce();
    error ZeroAddress();
    error InvalidSigner();

    bytes32 public constant DOMAIN_TYPEHASH =
        keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");

    bytes32 public constant EIP712MESSAGE_TYPEHASH =
        keccak256("EIP712Message(address owner,address spender,uint256 amount,uint256 nonce,uint256 deadline)");

    string public NAME;
    string public VERSION;

    bytes32 public immutable NAME_HASH = keccak256(bytes(NAME));
    bytes32 public immutable VERSION_HASH = keccak256(bytes(VERSION));

    // Replay protection

    mapping(address => uint256) public nonces;

    constructor(string memory name, string memory version) {
        NAME = name;
        VERSION = version;
    }

    // 1. Generate domain separator

    function domainSeparator() public view returns (bytes32) {
        return keccak256(abi.encode(DOMAIN_TYPEHASH, NAME_HASH, VERSION_HASH, block.chainid, address(this)));
    }

    // 2. Hash the authorization struct

    function hashAuthorization(EIP712Message memory auth) public pure returns (bytes32) {
        return
            keccak256(
                abi.encode(EIP712MESSAGE_TYPEHASH, auth.owner, auth.spender, auth.amount, auth.nonce, auth.deadline)
            );
    }

    // 3. Generate final EIP-712 digest

    function getDigest(EIP712Message memory auth) public view returns (bytes32) {
        bytes32 structHash = hashAuthorization(auth);

        return keccak256(abi.encodePacked("\x19\x01", domainSeparator(), structHash));
    }

    // 4. Verify and consume signature

    function executeAuthorization(EIP712Message calldata auth, uint8 v, bytes32 r, bytes32 s) external {
        if (block.timestamp >= auth.deadline) {
            revert SignatureExpired();
        }

        if (auth.nonce != nonces[auth.owner]) {
            revert InvalidNonce();
        }

        if (auth.owner == address(0)) {
            revert ZeroAddress();
        }

        bytes32 digest = getDigest(auth);

        address signer = ecrecover(digest, v, r, s);

        if (signer == address(0) || signer != auth.owner) {
            revert InvalidSigner();
        }

        // Consume nonce to prevent replay

        nonces[auth.owner]++;

        emit AuthorizationVerified(auth.owner, auth.spender, auth.amount);
    }
}
