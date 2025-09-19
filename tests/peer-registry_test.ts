import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.5.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.170.0/testing/asserts.ts';

Clarinet.test({
  name: "Peer Registry: Verify ability to create peer identity",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const peerId = '12345678-1234-1234-1234-123456789012';
    const peerName = 'Alice Network Node';

    const block = chain.mineBlock([
      Tx.contractCall('peer-registry', 'create-peer', [
        types.ascii(peerId),
        types.utf8(peerName),
        types.none(),
        types.none()
      ], deployer.address)
    ]);

    assertEquals(block.receipts[0].result, '(ok true)');
    
    const peerInfo = chain.callReadOnlyFn('peer-registry', 'get-peer', [types.ascii(peerId)], deployer.address);
    assertEquals(peerInfo.result, `(some {created-at: ${block.height}, description: none, metadata-uri: none, name: "${peerName}", owner: ${deployer.address}})`);
  }
});

Clarinet.test({
  name: "Peer Registry: Prevent duplicate peer creation",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const peerId = '12345678-1234-1234-1234-123456789012';
    const peerName = 'Alice Network Node';

    const block = chain.mineBlock([
      Tx.contractCall('peer-registry', 'create-peer', [
        types.ascii(peerId),
        types.utf8(peerName),
        types.none(),
        types.none()
      ], deployer.address),
      Tx.contractCall('peer-registry', 'create-peer', [
        types.ascii(peerId),
        types.utf8(peerName),
        types.none(),
        types.none()
      ], deployer.address)
    ]);

    assertEquals(block.receipts[0].result, '(ok true)');
    assertEquals(block.receipts[1].result, '(err u103)');
  }
});

Clarinet.test({
  name: "Peer Registry: Establish a relationship between peers",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const peerId1 = '12345678-1234-1234-1234-123456789012';
    const peerId2 = '87654321-4321-4321-4321-210987654321';
    const peerName1 = 'Alice Network Node';
    const peerName2 = 'Bob Network Node';

    const block = chain.mineBlock([
      Tx.contractCall('peer-registry', 'create-peer', [
        types.ascii(peerId1),
        types.utf8(peerName1),
        types.none(),
        types.none()
      ], deployer.address),
      Tx.contractCall('peer-registry', 'create-peer', [
        types.ascii(peerId2),
        types.utf8(peerName2),
        types.none(),
        types.none()
      ], deployer.address),
      Tx.contractCall('peer-registry', 'establish-relationship', [
        types.ascii(peerId1),
        types.ascii(peerId2),
        types.ascii('collaboration'),
        types.none()
      ], deployer.address)
    ]);

    assertEquals(block.receipts[2].result, '(ok true)');
    
    const relationshipInfo = chain.callReadOnlyFn('peer-registry', 'get-relationship', [
      types.ascii(peerId1), 
      types.ascii(peerId2)
    ], deployer.address);
    
    assertEquals(relationshipInfo.result, `(some {established-at: ${block.height}, metadata: none, relationship-type: "collaboration"})`);
  }
});

Clarinet.test({
  name: "Peer Registry: Prevent unauthorized relationship establishment",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const alice = accounts.get('wallet_1')!;
    const peerId1 = '12345678-1234-1234-1234-123456789012';
    const peerId2 = '87654321-4321-4321-4321-210987654321';
    const peerName1 = 'Alice Network Node';
    const peerName2 = 'Bob Network Node';

    const block = chain.mineBlock([
      Tx.contractCall('peer-registry', 'create-peer', [
        types.ascii(peerId1),
        types.utf8(peerName1),
        types.none(),
        types.none()
      ], deployer.address),
      Tx.contractCall('peer-registry', 'create-peer', [
        types.ascii(peerId2),
        types.utf8(peerName2),
        types.none(),
        types.none()
      ], deployer.address),
      Tx.contractCall('peer-registry', 'establish-relationship', [
        types.ascii(peerId1),
        types.ascii(peerId2),
        types.ascii('collaboration'),
        types.none()
      ], alice.address)
    ]);

    assertEquals(block.receipts[2].result, '(err u100)');
  }
});