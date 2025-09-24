// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {HappyToken} from "../src/HappyToken.sol";
import {MerkleAirDrop} from "../src/MerkleAirDrop.sol";
import {IERC20, SafeERC20} from "@openzeppelin/contracts/contracts/token/ERC20/utils/SafeERC20.sol";
import {ZkSyncChainChecker} from "lib/foundry-devops/src/ZkSyncChainChecker.sol";
import {Deploy} from "../script/Deploy.s.sol";

contract MerkleAirDropTest is Test, ZkSyncChainChecker {
    HappyToken public hpt;
    MerkleAirDrop public airdrop;

    bytes32 merkelRoot = 0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;
    address user;
    address gasPayer;
    uint256 userPrivateKey;
    uint256 public AMOUNT_TO_SEND = 25 * 4e18;
    uint256 public AMOUNT_TO_CLAIM = 25 * 1e18;
    bytes32 proofOne = 0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a;
    bytes32 proofTwo = 0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576;
    bytes32[] public PROOF = [proofOne, proofTwo];

    function setUp() public {
        if (!isZkSyncChain()) {
            Deploy deploy = new Deploy();
            (hpt, airdrop) = deploy.run();
        } else {
            hpt = new HappyToken();
            airdrop = new MerkleAirDrop(merkelRoot, IERC20(address(hpt)));
            hpt.mint(address(airdrop), AMOUNT_TO_SEND);
        }
        (user, userPrivateKey) = makeAddrAndKey("user");
        gasPayer = makeAddr("gasPayer");
    }

    function testUserCanClaim() public {
        uint256 balanceOfUser = hpt.balanceOf(user);
        bytes32 digest = airdrop.getMessageHash(user, AMOUNT_TO_CLAIM);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(userPrivateKey, digest);
        vm.prank(gasPayer);
        airdrop.claim(user, AMOUNT_TO_CLAIM, PROOF, v, r, s);
        uint256 afterBalanceOfUser = hpt.balanceOf(user);
        assertEq(afterBalanceOfUser - balanceOfUser, AMOUNT_TO_CLAIM);
    }
}
