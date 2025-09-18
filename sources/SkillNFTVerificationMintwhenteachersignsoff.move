module MyModule::SkillNFTVerification {
    use aptos_framework::signer;
    use std::string::{Self, String};
    use std::vector;

    /// Struct representing a Skill NFT with verification status
    struct SkillNFT has store, key {
        skill_name: String,        // Name of the skill (e.g., "Python Programming")
        student_address: address,   // Address of the student
        teacher_address: address,   // Address of the teacher who can verify
        is_verified: bool,         // Verification status
        mint_timestamp: u64,       // When the NFT was created
    }

    /// Struct to store teacher authorization
    struct TeacherRegistry has store, key {
        authorized_teachers: vector<address>, // List of authorized teachers
    }

    /// Function to create a new skill NFT (initially unverified)
    /// Can be called by a student to register for skill verification
    public fun create_skill_nft(
        student: &signer, 
        skill_name: String, 
        teacher_address: address
    ) {
        let student_addr = signer::address_of(student);
        
        let skill_nft = SkillNFT {
            skill_name,
            student_address: student_addr,
            teacher_address,
            is_verified: false,
            mint_timestamp: 0, // Will be updated when verified
        };
        
        move_to(student, skill_nft);
    }

    /// Function for teacher to verify and mint the skill NFT
    /// Only the designated teacher can verify the specific student's skill
    public fun verify_and_mint_skill(
        teacher: &signer, 
        student_address: address,
        timestamp: u64
    ) acquires SkillNFT {
        let teacher_addr = signer::address_of(teacher);
        let skill_nft = borrow_global_mut<SkillNFT>(student_address);
        
        // Verify that the caller is the designated teacher for this skill
        assert!(skill_nft.teacher_address == teacher_addr, 1);
        
        // Verify and mint the NFT
        skill_nft.is_verified = true;
        skill_nft.mint_timestamp = timestamp;
    }
}