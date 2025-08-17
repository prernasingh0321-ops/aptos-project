module MyModule::NFTKitTracker {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use std::vector;

    /// Struct representing an NFT kit with component tracking
    struct NFTKit has store, key {
        kit_id: u64,
        total_components: u64,
        collected_components: vector<u64>,
        deposit_amount: u64,
        owner: address,
    }

    /// Error codes
    const E_KIT_NOT_FOUND: u64 = 1;
    const E_COMPONENT_ALREADY_COLLECTED: u64 = 2;
    const E_INSUFFICIENT_DEPOSIT: u64 = 3;

    /// Function to create a new NFT kit with required deposit
    public fun create_nft_kit(
        owner: &signer, 
        kit_id: u64, 
        total_components: u64, 
        deposit_amount: u64
    ) {
        let owner_addr = signer::address_of(owner);
        
        // Transfer deposit from owner
        let deposit = coin::withdraw<AptosCoin>(owner, deposit_amount);
        coin::deposit<AptosCoin>(owner_addr, deposit);
        
        let kit = NFTKit {
            kit_id,
            total_components,
            collected_components: vector::empty<u64>(),
            deposit_amount,
            owner: owner_addr,
        };
        
        move_to(owner, kit);
    }

    /// Function to add component and refund deposit for missing parts
    public fun collect_component(
        collector: &signer,
        kit_owner: address,
        component_id: u64
    ) acquires NFTKit {
        let kit = borrow_global_mut<NFTKit>(kit_owner);
        let collector_addr = signer::address_of(collector);
        
        // Check if component already collected
        assert!(!vector::contains(&kit.collected_components, &component_id), E_COMPONENT_ALREADY_COLLECTED);
        
        // Add component to collected list
        vector::push_back(&mut kit.collected_components, component_id);
        
        // Calculate refund amount per component
        let refund_per_component = kit.deposit_amount / kit.total_components;
        
        // Transfer refund to collector (simplified - in practice you'd need proper escrow)
        // Note: This requires the kit owner to have pre-funded the contract
        // or use a proper escrow mechanism
        coin::deposit<AptosCoin>(collector_addr, 
            coin::withdraw<AptosCoin>(collector, refund_per_component));
    }
}