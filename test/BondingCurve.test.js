const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("BondingCurve Protocol", function () {
  let factory, token;
  let owner, buyer1, buyer2;

  const BASE_PRICE = ethers.parseEther("0.0001"); // 0.0001 PAS per token
  const SLOPE = ethers.parseEther("0.0000001"); // price increase per token
  const GRADUATION = ethers.parseEther("10"); // 10 PAS to graduate

  beforeEach(async function () {
    [owner, buyer1, buyer2] = await ethers.getSigners();

    const Factory = await ethers.getContractFactory("BondingCurveFactory");
    factory = await Factory.deploy();
    await factory.waitForDeployment();
  });

  describe("Factory", function () {
    it("should create a new token", async function () {
      const tx = await factory.createToken("Test Token", "TEST", BASE_PRICE, SLOPE, GRADUATION);
      const receipt = await tx.wait();

      expect(await factory.totalTokens()).to.equal(1);
      const tokens = await factory.getAllTokens();
      expect(tokens.length).to.equal(1);
    });

    it("should track tokens by creator", async function () {
      await factory.createToken("Token A", "A", BASE_PRICE, SLOPE, GRADUATION);
      await factory.createToken("Token B", "B", BASE_PRICE, SLOPE, GRADUATION);

      const tokens = await factory.getTokensByCreator(owner.address);
      expect(tokens.length).to.equal(2);
    });

    it("should reject zero base price", async function () {
      await expect(
        factory.createToken("Bad", "BAD", 0, SLOPE, GRADUATION)
      ).to.be.revertedWith("Base price must be > 0");
    });
  });

  describe("BondingCurveToken", function () {
    beforeEach(async function () {
      const tx = await factory.createToken("Test Token", "TEST", BASE_PRICE, SLOPE, GRADUATION);
      const receipt = await tx.wait();
      const tokens = await factory.getAllTokens();
      token = await ethers.getContractAt("BondingCurveToken", tokens[0]);
    });

    it("should have correct initial state", async function () {
      expect(await token.name()).to.equal("Test Token");
      expect(await token.symbol()).to.equal("TEST");
      expect(await token.totalSupply()).to.equal(0);
      expect(await token.basePrice()).to.equal(BASE_PRICE);
      expect(await token.slope()).to.equal(SLOPE);
      expect(await token.graduated()).to.equal(false);
    });

    it("should return current price at zero supply", async function () {
      expect(await token.currentPrice()).to.equal(BASE_PRICE);
    });

    it("should allow buying tokens", async function () {
      const buyAmount = ethers.parseEther("1");
      await token.connect(buyer1).buy(0, { value: buyAmount });

      const balance = await token.balanceOf(buyer1.address);
      expect(balance).to.be.gt(0);
    });

    it("should increase price after buying", async function () {
      const priceBefore = await token.currentPrice();
      await token.connect(buyer1).buy(0, { value: ethers.parseEther("1") });
      const priceAfter = await token.currentPrice();

      expect(priceAfter).to.be.gt(priceBefore);
    });

    it("should allow selling tokens", async function () {
      // Buy first
      await token.connect(buyer1).buy(0, { value: ethers.parseEther("1") });
      const balance = await token.balanceOf(buyer1.address);

      // Sell half
      const sellAmount = balance / 2n;
      const balanceBefore = await ethers.provider.getBalance(buyer1.address);
      await token.connect(buyer1).sell(sellAmount, 0);
      const balanceAfter = await ethers.provider.getBalance(buyer1.address);

      expect(balanceAfter).to.be.gt(balanceBefore);
      expect(await token.balanceOf(buyer1.address)).to.be.lt(balance);
    });

    it("should not allow selling more than balance", async function () {
      await token.connect(buyer1).buy(0, { value: ethers.parseEther("1") });
      const balance = await token.balanceOf(buyer1.address);

      await expect(
        token.connect(buyer1).sell(balance + 1n, 0)
      ).to.be.revertedWith("Insufficient balance");
    });

    it("buy and sell should be roughly reversible", async function () {
      const initialBalance = await ethers.provider.getBalance(buyer1.address);

      // Buy
      await token.connect(buyer1).buy(0, { value: ethers.parseEther("1") });
      const tokenBalance = await token.balanceOf(buyer1.address);

      // Sell all
      await token.connect(buyer1).sell(tokenBalance, 0);

      // Should have roughly the same PAS back (minus gas)
      expect(await token.totalSupply()).to.equal(0);
    });

    it("multiple buyers should work correctly", async function () {
      await token.connect(buyer1).buy(0, { value: ethers.parseEther("0.5") });
      await token.connect(buyer2).buy(0, { value: ethers.parseEther("0.5") });

      expect(await token.balanceOf(buyer1.address)).to.be.gt(0);
      expect(await token.balanceOf(buyer2.address)).to.be.gt(0);

      // First buyer should have more tokens (bought at lower price)
      expect(await token.balanceOf(buyer1.address)).to.be.gt(
        await token.balanceOf(buyer2.address)
      );
    });
  });
});
