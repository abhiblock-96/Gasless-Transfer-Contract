// SPDX-License-Identifier: MIT
pragma solidity ^0.8.5;

import {Test} from "forge-std/Test.sol";
import {EIP712Demo} from "src/ERC712.sol";

contract BaseContract is Test {
    EIP712Demo internal eip712;

    uint256 internal maxPrivateKey;
    address internal max;
    address internal joe;
    address internal attacker;

    string internal constant NAME = "FomoBlock";
    string internal constant VERSION = "1";
    uint8 constant AMOUNT = 100;

    function setUp() external {
        eip712 = new EIP712Demo(NAME, VERSION);

        maxPrivateKey = 0xAe119;
        max = vm.addr(maxPrivateKey);
        joe = makeAddr("joe");
        attacker = makeAddr("attacker");
    }

    function _getAuthorization() internal view returns (EIP712Demo.EIP712Message memory) {
        return EIP712Demo.EIP712Message({
            owner: max, spender: joe, amount: AMOUNT, nonce: 0, deadline: block.timestamp + 1 hours
        });
    }

    function _signAndExecuteAuthorization() internal {
        EIP712Demo.EIP712Message memory auth = _getAuthorization();
        bytes32 digest = eip712.getDigest(auth);

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(maxPrivateKey, digest);

        eip712.executeAuthorization(auth, v, r, s);
    }
}
