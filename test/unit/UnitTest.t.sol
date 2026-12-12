// SPDX-License-Identifier: MIT
pragma solidity ^0.8.5;

import {BaseContract} from "test/helper/BaseContract.t.sol";
import {EIP712Demo} from "src/ERC712.sol";

contract UnitTest is BaseContract {
    function test_DomainSeparatorMatchesExpectedHash() external view {
        bytes32 expected = keccak256(
            abi.encode(
                eip712.DOMAIN_TYPEHASH(), eip712.NAME_HASH(), eip712.VERSION_HASH(), block.chainid, address(eip712)
            )
        );

        assertEq(eip712.domainSeparator(), expected);
    }

    function test_HashAuthorizationMatchesExpectedHash() external view {
        EIP712Demo.EIP712Message memory auth = _getAuthorization();
        bytes32 expected =
            keccak256(abi.encode(eip712.EIP712MESSAGE_TYPEHASH(), max, joe, AMOUNT, eip712.nonces(max), auth.deadline));

        assertEq(eip712.hashAuthorization(auth), expected);
    }

    function test_GetDigestMatchesExpectedHash() external view {
        EIP712Demo.EIP712Message memory auth = _getAuthorization();
        bytes32 expected =
            keccak256(abi.encodePacked("\x19\x01", eip712.domainSeparator(), eip712.hashAuthorization(auth)));

        assertEq(eip712.getDigest(auth), expected);
    }

    function test_RecoversCorrectSignerFromSignature() external view {
        EIP712Demo.EIP712Message memory auth = _getAuthorization();
        bytes32 digest = eip712.getDigest(auth);

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(maxPrivateKey, digest);

        address signer = ecrecover(digest, v, r, s);

        assertEq(max, signer);
    }

    function test_ExecuteAuthorizationIncrementsNonce() external {
        EIP712Demo.EIP712Message memory auth = _getAuthorization();
        uint256 initialNonce = eip712.nonces(auth.owner);

        _signAndExecuteAuthorization();

        uint256 finalNonce = eip712.nonces(auth.owner);

        assertEq(finalNonce, initialNonce + 1);
    }

    function test_RevertWhenSignatureIsExpired() external {
        EIP712Demo.EIP712Message memory auth = _getAuthorization();
        bytes32 digest = eip712.getDigest(auth);

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(maxPrivateKey, digest);

        vm.warp(auth.deadline + 1);
        vm.expectRevert(EIP712Demo.SignatureExpired.selector);
        eip712.executeAuthorization(auth, v, r, s);
    }

    function test_RevertWhenNonceHasAlreadyBeenUsed() external {
        _signAndExecuteAuthorization();
        EIP712Demo.EIP712Message memory auth = _getAuthorization();
        bytes32 digest = eip712.getDigest(auth);

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(maxPrivateKey, digest);

        vm.expectRevert(EIP712Demo.InvalidNonce.selector);
        eip712.executeAuthorization(auth, v, r, s);
    }
}

