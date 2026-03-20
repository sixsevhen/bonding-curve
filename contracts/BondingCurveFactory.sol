// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./BondingCurveToken.sol";

/**
 * @title BondingCurveFactory
 * @notice Deploys new BondingCurveToken instances in a single transaction.
 *         Anyone can launch a fair token — no presale, no team allocation.
 */
contract BondingCurveFactory {
    address[] public allTokens;
    mapping(address => address[]) public tokensByCreator;

    event TokenLaunched(
        address indexed token,
        address indexed creator,
        string name,
        string symbol,
        uint256 basePrice,
        uint256 slope,
        uint256 graduationThreshold
    );

    /// @notice Create a new bonding curve token
    /// @param _name Token name
    /// @param _symbol Token symbol
    /// @param _basePrice Starting price in wei per 1e18 tokens
    /// @param _slope Price increase per 1e18 tokens of supply
    /// @param _graduationThreshold PAS balance to trigger graduation
    function createToken(
        string calldata _name,
        string calldata _symbol,
        uint256 _basePrice,
        uint256 _slope,
        uint256 _graduationThreshold
    ) external returns (address) {
        require(_basePrice > 0, "Base price must be > 0");
        require(_slope > 0, "Slope must be > 0");

        BondingCurveToken token = new BondingCurveToken(
            _name,
            _symbol,
            _basePrice,
            _slope,
            _graduationThreshold,
            msg.sender
        );

        address tokenAddr = address(token);
        allTokens.push(tokenAddr);
        tokensByCreator[msg.sender].push(tokenAddr);

        emit TokenLaunched(
            tokenAddr,
            msg.sender,
            _name,
            _symbol,
            _basePrice,
            _slope,
            _graduationThreshold
        );

        return tokenAddr;
    }

    /// @notice Get total number of launched tokens
    function totalTokens() external view returns (uint256) {
        return allTokens.length;
    }

    /// @notice Get all token addresses
    function getAllTokens() external view returns (address[] memory) {
        return allTokens;
    }

    /// @notice Get tokens created by a specific address
    function getTokensByCreator(address _creator) external view returns (address[] memory) {
        return tokensByCreator[_creator];
    }
}
