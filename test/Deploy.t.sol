// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "forge-std/Test.sol";
import { Deploy } from "../script/Deploy.s.sol";

contract DeployTest is Test {
  uint256 constant DEPLOYER_PK = 0xD3B10E;
  address constant ADMIN = address(0xAD);
  address constant CURATOR = address(0xC0);
  address constant ISSUER = address(0x155);

  function test_deployHandsRolesToTheAdmin() public {
    string memory dir = string.concat(vm.projectRoot(), "/cache");
    address deployer = vm.addr(DEPLOYER_PK);

    Deploy.Deployment memory d = new Deploy().deploy(DEPLOYER_PK, ADMIN, CURATOR, ISSUER, dir);

    // The deployer keeps nothing
    assertEq(d.alma.admin(), ADMIN);
    assertEq(d.atlas.admin(), ADMIN);
    assertEq(d.atlas.curator(), CURATOR);
    assertTrue(d.alma.issuers(ISSUER));
    assertFalse(d.alma.issuers(deployer));
    assertEq(address(d.atlas.alma()), address(d.alma));

    // The deployment file is written and parseable
    string memory json = vm.readFile(string.concat(dir, "/", vm.toString(block.chainid), ".json"));
    assertEq(vm.parseJsonAddress(json, ".almaAnchorRegistry"), address(d.alma));
    assertEq(vm.parseJsonAddress(json, ".atlasRegistry"), address(d.atlas));
    assertEq(vm.parseJsonAddress(json, ".admin"), ADMIN);
  }

  function test_withoutAnAdminTheDeployerKeepsTheRoles() public {
    address deployer = vm.addr(DEPLOYER_PK);

    Deploy.Deployment memory d =
      new Deploy().deploy(DEPLOYER_PK, deployer, deployer, address(0), string.concat(vm.projectRoot(), "/cache"));

    assertEq(d.alma.admin(), deployer);
    assertEq(d.atlas.admin(), deployer);
    assertEq(d.atlas.curator(), deployer);
    assertFalse(d.alma.issuers(deployer));
  }
}
