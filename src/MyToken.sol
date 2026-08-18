//SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title MyToken
 * @author Nilesh Shinde
 * @dev ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
 */
contract MyToken is ERC20, AccessControl {
    ////////////////////////////////////////
    //Errors                              //
    ////////////////////////////////////////
    error MyToken__AddressIsZero();
    error MyToken__AmountIsZero();

    ////////////////////////////////////////
    //State Variables                     //
    ////////////////////////////////////////
    bytes32 private constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 private constant BURNER_ROLE = keccak256("BURNER_ROLE");

    ////////////////////////////////////////
    //Modifiers                           //
    ////////////////////////////////////////
    modifier checkAddressIsValid(address _address) {
        if (_address == address(0)) {
            revert MyToken__AddressIsZero();
        }
        _;
    }

    modifier checkAmountIsValid(uint256 _amount) {
        if (_amount == 0) {
            revert MyToken__AmountIsZero();
        }
        _;
    }

    ////////////////////////////////////////
    //Functions                           //
    ////////////////////////////////////////
    constructor(address _admin) ERC20("MyToken", "MYT") checkAddressIsValid(_admin) {
        _grantRole(DEFAULT_ADMIN_ROLE, _admin);
    }

    ////////////////////////////////////////
    //External Functions                  //
    ////////////////////////////////////////
    /**
     * @notice Can mint new tokens for the user.
     * @param _to Address of the user.
     * @param _amount Amount of the tokens to mint.
     * @dev Only the authorized address(es) can able to mint tokens (Who have the 'MINTER_ROLE').
     */
    function mint(address _to, uint256 _amount)
        external
        checkAddressIsValid(_to)
        checkAmountIsValid(_amount)
        onlyRole(MINTER_ROLE)
    {
        _mint(_to, _amount);
    }

    /**
     * @notice Can 'burn' tokens of the user.
     * @param _for Address for which tokens to burn.
     * @param _amount Amount to burn.
     * @dev Only the authorized addresses, who have the 'BURNER_ROLE' can able to 'burn'.
     */
    function burn(address _for, uint256 _amount)
        external
        checkAddressIsValid(_for)
        checkAmountIsValid(_amount)
        onlyRole(BURNER_ROLE)
    {
        _burn(_for, _amount);
    }
}
