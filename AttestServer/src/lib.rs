pub mod app_attest_api {
    use appattest::assertion::Assertion;
    use appattest::attestation::{fetch_apple_root_cert_pem, Attestation};
    use sha2::{Sha256, Digest};
    use base64::prelude::*;
    use std::fs;
    use std::path::Path;
    use rand_chacha::ChaCha12Rng;
    use rand_chacha::rand_core::{ SeedableRng};

    // use aws_lc_rs::digest::{digest, SHA256};


    // 16byteのchallengeを作成
    #[cfg(target_os="macos")]
    pub fn generateChallenge() -> Vec<u8>{
        use rand_chacha::rand_core::RngCore;

        let mut rng = ChaCha12Rng::from_seed(Default::default());
        // let challenge = rng.next_u64();
        let mut challenge = [0u8; 16];
        rng.fill_bytes(&mut challenge);
        println!("challenge: {:?}", challenge);
        
        let challenge_base64 = BASE64_STANDARD.encode(challenge);
        let challenge_vec = challenge_base64.as_bytes().to_vec();
        // let challenge_data: [u8; 32] = Sha256::digest(challenge).into();
        // let byte_slice: &[u8] = challenge.as_slice();
        // let byte_vec: Vec<u8> = byte_slice.to_vec();
        return challenge_vec;
    }
    #[cfg(target_os="linux")]
    pub fn generateChallenge() -> Vec<u8>{

        let challenge: &[u8; 16] = b"1234567890abcdef";
        let challenge_base64 = BASE64_STANDARD.encode(challenge);
        let challenge_vec = challenge_base64.as_bytes().to_vec();
        // let challenge_data: [u8; 32] = Sha256::digest(challenge).into();
        // let byte_slice: &[u8] = challenge.as_slice();
        // let byte_vec: Vec<u8> = byte_slice.to_vec();
        return challenge_vec;
    }

    pub fn verify_attestation(
        base64_cbor: &str,
        challenge: &str,
        app_id: &str,
        key_id: &str,
        root_cert_pem: &[u8],
    ) -> Result<(), appattest::error::AppAttestError> {
        let cbor = Attestation::decode_base64(base64_cbor)?;
        let attestation = Attestation::from_cbor_bytes(&cbor)?;

        let (public_key_bytes, receipt) =
            attestation.verify(challenge, app_id, key_id, root_cert_pem)?;

        // Store public_key_bytes (65-byte uncompressed P-256 point) for assertion verification.
        // Store receipt if you use the DeviceCheck receipt service.
        println!("ok: public_key_bytes: {:?}, receipt: {:?}", public_key_bytes, receipt);


        let pubkey_path = Path::new("./public_key.txt");
        let counter_path = Path::new("./counter.txt");
        let counter = "0";
        fs::write(pubkey_path, &public_key_bytes).expect("fail to write pubkey");
        fs::write(counter_path, counter).expect("failed to write counter");
        Ok(())
    }

    pub fn verify_assertion(
        base64_cbor: &str,
        client_data_json: &[u8],
        challenge: &str,
        app_id: &str,
        public_key_bytes: &[u8],
        previous_counter: u32,
        stored_challenge: &str,
    ) -> Result<(), appattest::error::AppAttestError> {
        let client_data_hash: [u8; 32] = Sha256::digest(client_data_json).into();
        let byte_slice: &[u8] = client_data_hash.as_slice();

        // let client_data_hash = digest(&SHA256, client_data_json);

        let mut buf = [0u8; 1024];
        let assertion = Assertion::from_base64(base64_cbor, &mut buf).expect("failed to base64");

        assertion.verify(
            byte_slice.as_ref(),
            challenge,
            app_id,
            public_key_bytes,
            previous_counter,
            stored_challenge,
        )
    }

}
