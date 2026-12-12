// SPDX-License-Identifier: MIT
pragma solidity ^0.8.5;

import {BaseContract} from "test/helper/BaseContract.t.sol";
import {EIP712Demo} from "src/ERC712.sol";

contract UnitTest is BaseContract {
    function test_DomainSeparator() external view {
        bytes32 expected = keccak256(
            abi.encode(
                eip712.DOMAIN_TYPEHASH(), eip712.NAME_HASH(), eip712.VERSION_HASH(), block.chainid, address(eip712)
            )
        );

        assertEq(eip712.domainSeparator(), expected);
    }

    function test_TypeHash() external view {
        EIP712Demo.EIP712Message memory auth = _getAuthorization();
        bytes32 expected =
            keccak256(abi.encode(eip712.EIP712MESSAGE_TYPEHASH(), max, joe, AMOUNT, eip712.nonces(max), auth.deadline));

        assertEq(eip712.hashAuthorization(auth), expected);
    }
}
