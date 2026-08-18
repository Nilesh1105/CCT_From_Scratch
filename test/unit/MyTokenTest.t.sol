//SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken myToken;

    address admin = makeAddr("admin");
    address minter = makeAddr("minter");
    address burner = makeAddr("burner");
    address user = makeAddr("user");

    function setUp() public {
        myToken = new MyToken(admin);
    }

    function test__adminHaveDefaultAdminRole() public {
        assertTrue(myToken.hasRole(myToken.DEFAULT_ADMIN_ROLE(), admin));
    }

    function test__adminCanGrantMinterRole() public {
        vm.startPrank(admin);
        myToken.grantRole(myToken.MINTER_ROLE(), minter);
        vm.stopPrank();
        assertTrue(myToken.hasRole(myToken.MINTER_ROLE(), minter));
        assertFalse(myToken.hasRole(myToken.MINTER_ROLE(), user));
    }

    function test__addressWithMinterRoleCanMint() public {
        uint256 tokensToMint = 100 ether;

        vm.startPrank(admin);
        myToken.grantRole(myToken.MINTER_ROLE(), minter);
        vm.stopPrank();

        vm.prank(minter);
        myToken.mint(user, tokensToMint);

        assertEq(myToken.balanceOf(user), tokensToMint);
    }

    function test__addressWithoutMinterRoleCanNotMint() public {
        uint256 tokensToMint = 100 ether;

        vm.prank(user);
        vm.expectRevert();
        myToken.mint(user, tokensToMint);
    }

    function test__adminCanGrantBurnerRole() public {
        vm.startPrank(admin);
        myToken.grantRole(myToken.BURNER_ROLE(), burner);
        vm.stopPrank();

        assertTrue(myToken.hasRole(myToken.BURNER_ROLE(), burner));
    }

    function test__addressWithBurnerRoleCanBurnTheTokens() public {
        uint256 tokensToMint = 100 ether;
        uint256 tokensToBurn = 40 ether;

        vm.startPrank(admin);
        myToken.grantRole(myToken.MINTER_ROLE(), minter);
        myToken.grantRole(myToken.BURNER_ROLE(), burner);
        vm.stopPrank();

        vm.prank(minter);
        myToken.mint(user, tokensToMint);

        vm.prank(burner);
        myToken.burn(user, tokensToBurn);

        assertEq(myToken.balanceOf(user), tokensToMint - tokensToBurn);
    }

    function test__addressWithoutBurnerRoleReverts() public {
        vm.prank(user);
        vm.expectRevert();
        myToken.burn(admin, 10 ether);
    }
}
