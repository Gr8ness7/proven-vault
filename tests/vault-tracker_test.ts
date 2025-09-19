import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "User can register successfully",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const block = chain.mineBlock([
            Tx.contractCall('vault-tracker', 'register-user', 
                [types.utf8('fitness_pro')], 
                deployer.address)
        ]);

        assertEquals(block.receipts.length, 1);
        assertEquals(block.receipts[0].result, '(ok true)');
    }
});

Clarinet.test({
    name: "User can log exercise successfully",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        
        // First register user
        chain.mineBlock([
            Tx.contractCall('vault-tracker', 'register-user', 
                [types.utf8('fitness_pro')], 
                deployer.address)
        ]);

        // Then log exercise
        const block = chain.mineBlock([
            Tx.contractCall('vault-tracker', 'log-exercise', 
                [
                    types.utf8('running'), 
                    types.uint(30), 
                    types.uint(300), 
                    types.none()
                ], 
                deployer.address)
        ]);

        assertEquals(block.receipts.length, 1);
        assertEquals(block.receipts[0].result.startsWith('(ok'), true);
    }
});

Clarinet.test({
    name: "Can create fitness challenge",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const block = chain.mineBlock([
            Tx.contractCall('vault-tracker', 'create-fitness-challenge', 
                [
                    types.utf8('30 Day Challenge'),
                    types.utf8('Complete 30 workouts in 30 days'),
                    types.uint(100),  // start timestamp
                    types.uint(200),  // end timestamp
                    types.uint(30),   // workout goal
                    types.uint(15),   // min workout duration
                    types.uint(1000)  // reward tokens
                ], 
                deployer.address)
        ]);

        assertEquals(block.receipts.length, 1);
        assertEquals(block.receipts[0].result.startsWith('(ok'), true);
    }
});

Clarinet.test({
    name: "Can join fitness challenge",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        
        // First create a challenge
        const createBlock = chain.mineBlock([
            Tx.contractCall('vault-tracker', 'create-fitness-challenge', 
                [
                    types.utf8('30 Day Challenge'),
                    types.utf8('Complete 30 workouts in 30 days'),
                    types.uint(100),  // start timestamp
                    types.uint(200),  // end timestamp
                    types.uint(30),   // workout goal
                    types.uint(15),   // min workout duration
                    types.uint(1000)  // reward tokens
                ], 
                deployer.address)
        ]);

        // Get the challenge ID from the result
        const challengeId = createBlock.receipts[0].result.match(/\(ok u(\d+)\)/)[1];

        // Then join the challenge
        const joinBlock = chain.mineBlock([
            Tx.contractCall('vault-tracker', 'join-fitness-challenge', 
                [types.uint(challengeId)], 
                deployer.address)
        ]);

        assertEquals(joinBlock.receipts.length, 1);
        assertEquals(joinBlock.receipts[0].result, '(ok true)');
    }
});