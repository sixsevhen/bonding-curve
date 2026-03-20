// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title BondingCurveToken
 * @notice ERC20 token with linear bonding curve pricing.
 *         price = basePrice + slope * totalSupply
 *         Buy: send PAS, receive tokens minted along the curve.
 *         Sell: burn tokens, receive PAS back along the curve.
 */
contract BondingCurveToken is ERC20 {
    uint256 public basePrice;   // wei per token (at supply = 0)
    uint256 public slope;       // wei per token per token of supply
    address public factory;
    address public creator;
    bool public graduated;
    uint256 public graduationThreshold; // PAS balance to trigger graduation

    uint256 constant PRECISION = 1e18;

    event TokensBought(address indexed buyer, uint256 pasPaid, uint256 tokensMinted);
    event TokensSold(address indexed seller, uint256 tokensReturned, uint256 pasReceived);
    event Graduated(uint256 liquidity);

    constructor(
        string memory _name,
        string memory _symbol,
        uint256 _basePrice,
        uint256 _slope,
        uint256 _graduationThreshold,
        address _creator
    ) ERC20(_name, _symbol) {
        basePrice = _basePrice;
        slope = _slope;
        graduationThreshold = _graduationThreshold;
        creator = _creator;
        factory = msg.sender;
    }

    /// @notice Current price per token at the current supply level
    function currentPrice() public view returns (uint256) {
        return basePrice + (slope * totalSupply()) / PRECISION;
    }

    /// @notice Cost to buy `amount` tokens (in wei) from the current supply
    /// cost = basePrice * amount + slope * (currentSupply * amount + amount^2 / 2) / PRECISION
    function getBuyCost(uint256 amount) public view returns (uint256) {
        uint256 supply = totalSupply();
        // cost = basePrice * amount / PRECISION + slope * (supply * amount + amount^2 / 2) / PRECISION^2
        uint256 linearPart = (basePrice * amount) / PRECISION;
        uint256 quadPart = (slope * ((supply * amount) / PRECISION + (amount * amount) / (2 * PRECISION))) / PRECISION;
        return linearPart + quadPart;
    }

    /// @notice PAS received for selling `amount` tokens from current supply
    function getSellReturn(uint256 amount) public view returns (uint256) {
        uint256 supply = totalSupply();
        require(amount <= supply, "Amount exceeds supply");
        uint256 newSupply = supply - amount;
        // Return = integral from newSupply to supply
        uint256 linearPart = (basePrice * amount) / PRECISION;
        uint256 quadPart = (slope * ((newSupply * amount) / PRECISION + (amount * amount) / (2 * PRECISION))) / PRECISION;
        return linearPart + quadPart;
    }

    /// @notice Buy tokens by sending PAS
    function buy(uint256 minTokens) external payable {
        require(msg.value > 0, "Send PAS to buy");
        require(!graduated, "Token graduated");

        // Binary search for token amount that costs <= msg.value
        uint256 lo = 0;
        uint256 hi = (msg.value * PRECISION) / basePrice + PRECISION; // upper bound estimate
        while (lo < hi) {
            uint256 mid = (lo + hi + 1) / 2;
            if (getBuyCost(mid) <= msg.value) {
                lo = mid;
            } else {
                hi = mid - 1;
            }
        }
        uint256 tokenAmount = lo;
        require(tokenAmount >= minTokens, "Slippage: too few tokens");
        require(tokenAmount > 0, "Amount too small");

        uint256 cost = getBuyCost(tokenAmount);
        _mint(msg.sender, tokenAmount);

        // Refund excess
        uint256 refund = msg.value - cost;
        if (refund > 0) {
            (bool ok, ) = msg.sender.call{value: refund}("");
            require(ok, "Refund failed");
        }

        emit TokensBought(msg.sender, cost, tokenAmount);

        // Check graduation
        if (address(this).balance >= graduationThreshold && !graduated) {
            graduated = true;
            emit Graduated(address(this).balance);
        }
    }

    /// @notice Sell tokens back to the curve
    function sell(uint256 tokenAmount, uint256 minPas) external {
        require(tokenAmount > 0, "Amount must be > 0");
        require(balanceOf(msg.sender) >= tokenAmount, "Insufficient balance");
        require(!graduated, "Token graduated");

        uint256 pasReturn = getSellReturn(tokenAmount);
        require(pasReturn >= minPas, "Slippage: too little PAS");
        require(address(this).balance >= pasReturn, "Insufficient liquidity");

        _burn(msg.sender, tokenAmount);

        (bool ok, ) = msg.sender.call{value: pasReturn}("");
        require(ok, "PAS transfer failed");

        emit TokensSold(msg.sender, tokenAmount, pasReturn);
    }

    receive() external payable {}
}
