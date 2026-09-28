// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Script, console2 } from "forge-std/Script.sol";
import { AlmaAnchorRegistry } from "../src/AlmaAnchorRegistry.sol";
import { AtlasRegistry, IAlmaAnchors } from "../src/AtlasRegistry.sol";

/// @notice Deploys the shared rails (AlmaAnchorRegistry and AtlasRegistry) and hands their roles to the admin.
/// @dev Worlds anchor their own organizations afterwards, through an issuer the admin appoints.
///      Environment:
///      - PRIVATE_KEY (required): deployer only; it keeps no role.
///      - ADMIN_ADDRESS (default: deployer): admin of both registries.
///      - CURATOR_ADDRESS (default: ADMIN_ADDRESS): Atlas curator.
///      - ISSUER_ADDRESS (optional): first ALMA issuer (may anchor organizations for their controllers).
///      - DEPLOYMENTS_DIR (default: <project>/deployments): where <chainId>.json is written.
contract Deploy is Script {
  struct Deployment {
    address deployer;
    address admin;
    address curator;
    address issuer;
    AlmaAnchorRegistry alma;
    AtlasRegistry atlas;
    uint256 deployBlock;
  }

  function run() external returns (Deployment memory) {
    uint256 pk = vm.envUint("PRIVATE_KEY");
    address admin = vm.envOr("ADMIN_ADDRESS", vm.addr(pk));
    string memory dir = vm.envOr("DEPLOYMENTS_DIR", string.concat(vm.projectRoot(), "/deployments"));
    return deploy(pk, admin, vm.envOr("CURATOR_ADDRESS", admin), vm.envOr("ISSUER_ADDRESS", address(0)), dir);
  }

  function deploy(uint256 pk, address admin, address curator, address issuer, string memory dir)
    public
    returns (Deployment memory d)
  {
    d.deployer = vm.addr(pk);
    d.admin = admin;
    d.curator = curator;
    d.issuer = issuer;
    d.deployBlock = block.number;

    vm.startBroadcast(pk);
    d.alma = new AlmaAnchorRegistry(d.deployer);
    if (d.issuer != address(0)) d.alma.setIssuer(d.issuer, true);
    d.atlas = new AtlasRegistry(IAlmaAnchors(address(d.alma)), d.deployer, d.curator);
    if (d.admin != d.deployer) {
      d.alma.transferAdmin(d.admin);
      d.atlas.transferAdmin(d.admin);
    }
    vm.stopBroadcast();

    _writeDeployment(d, dir);
  }

  function _writeDeployment(Deployment memory d, string memory dir) internal {
    string memory root = "root";
    vm.serializeUint(root, "chainId", block.chainid);
    vm.serializeAddress(root, "admin", d.admin);
    vm.serializeAddress(root, "curator", d.curator);
    vm.serializeAddress(root, "almaAnchorRegistry", address(d.alma));
    vm.serializeAddress(root, "atlasRegistry", address(d.atlas));
    // Head before the first broadcast: a safe lower bound for indexers that sync from the deploy block.
    string memory json = vm.serializeUint(root, "deployBlock", d.deployBlock);

    string memory path = string.concat(dir, "/", vm.toString(block.chainid), ".json");
    vm.writeJson(json, path);
    console2.log("Deployment written to", path);
  }
}
