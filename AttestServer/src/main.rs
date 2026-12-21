mod proto_module {
    tonic::include_proto!("appattest");
}

use appattest::attestation;
use proto_module::{
    app_attest_server::{AppAttest,AppAttestServer},
    AdderRequest, AdderResponse, ChallengeResponse, VerifyAttestationObjectRequest, VerifyAttestationObjectResponse, VerifyAssertionRequest, VerifyAssertionResponse
};

use tonic::{transport::Server, Request, Response, Status, service::Interceptor, codegen::InterceptedService};
// use AttestServer::app_attest_api::*;
use AttestServer::app_attest_api;
use std::{fs, path::Path};
use base64::prelude::*;
use sha2::{Sha256, Digest};
// use tonic_middleware::RequestInterceptor;

pub struct MyAdder {}

static bundleID: &str = "com.towasakurada.appattestpractice";
static AppID: &str = "LMUVG7YFCW.com.towasakurada.appattestpractice";


fn intercept(mut req: Request<()>) -> Result<Request<()>, Status> {
    println!("intercepting request: {req:?}");

    Ok(req)
}

#[tonic::async_trait]
impl AppAttest for MyAdder {
    async fn adder(
        &self,
        request: Request<AdderRequest>,
    ) -> Result<Response<AdderResponse>, Status> {
        
        let req = request.into_inner();

        let ans = req.num1 + req.num2;

	    let response = AdderResponse {
            ans: ans
        };
        Ok(Response::new(response))
    }

    async fn challenge(
        &self,
        request: Request<()>,
    ) -> Result<Response<ChallengeResponse>, Status> {
        let challenge = app_attest_api::generateChallenge();

        let path = Path::new("./challenge.txt");
        fs::write("challenge.txt", &challenge).expect("fail to write challenge");
        println!("challenge: {:?}", challenge);
        let response = ChallengeResponse {
            challenge: challenge
        };
        Ok(Response::new(response))
    }

    async fn verify_assertion(
        &self,
        request: tonic::Request<VerifyAssertionRequest>,
    ) -> Result<Response<VerifyAssertionResponse>,Status>  {
        let request = request.into_inner();
        let assertionObject = request.attestation_object;
        let keyid = request.keyid;

        let assertionObject_str = assertionObject.as_str();

        // let pub_path = Path::new("./pubkey.txt");
        let pub_path = Path::new("./public_key.txt");
        let counter_path = Path::new("./counter.txt");
        let pubkey = fs::read(pub_path).expect("failed to read pubkey");
        let counter_vec = fs::read_to_string(counter_path).expect("failed to read counter");
        let counter: u32 = counter_vec.trim().parse().expect("failed to exchange type");
        let oldChallenge = fs::read_to_string("./challenge.txt").expect("failed to read challenge");

        // base64_cbor: &str,
        // client_data_json: &[u8],
        // challenge: &str,
        // app_id: &str,
        // public_key_bytes: &[u8],
        // previous_counter: u32,
        // stored_challenge: &str,

        // 署名された clientData (JSON) の中から challenge を取り出す
        let client_challenge = match serde_json::from_slice::<serde_json::Value>(&request.user_data)
            .ok()
            .and_then(|v| v.get("challenge")?.as_str().map(|s| s.to_string()))
        {
            Some(c) => c,
            None => {
                println!("AttestationError: challenge not found in clientData");
                return Ok(Response::new(VerifyAssertionResponse { result: false }));
            }
        };

        let result = match app_attest_api::verify_assertion(
            assertionObject_str,
            &request.user_data,
            &client_challenge,
            AppID,
            &pubkey,
            counter,
            &oldChallenge
        ) {
            Ok(_) => {
                true
            },
            Err(e) => {
                println!("AttestationError: {:?}", e);
                false
            }
        };


        let info = VerifyAssertionResponse {
            result: result
        };

        Ok(Response::new(info))
    }

    async fn verify_attestation_object(
        &self,
        request: tonic::Request<VerifyAttestationObjectRequest>,
    ) -> Result<Response<VerifyAttestationObjectResponse>,Status> {
        
        let request = request.into_inner();
        let attestationObject = request.attestation_object;
        let keyid = request.keyid;

        // let attestationObject_string = String::from_utf8(attestationObject).expect("failed to change attestation object to str");
        let attestationObject_str = attestationObject.as_str();

        // ファイルに書かれたchallengeを読み込む。
        let path = Path::new("./challenge.txt");
        let challenge = fs::read(path).expect("failed to read challenge");
        println!("challenge_open: {:?}", challenge);
        let challenge_string = String::from_utf8(challenge).expect("failed to exchange challenge to string");
        let challenge_str = challenge_string.as_str();

        // let challenge_data: [u8; 32] = Sha256::digest(challenge).into();
        // let byte_slice: &[u8] = challenge_data.as_slice();
        // let byte_vec: Vec<u8> = byte_slice.to_vec();

        // let challenge_string = String::from_utf8(challenge).expect("failed to change challenge to str");
        // let challenge_sha = challenge.
        // let challenge_base64 = BASE64_STANDARD.encode(challenge);
        // let challenge_str = challenge_base64.as_str();
        // println!("challenge_str: {:?}", challenge_str);

        let keyid_str = keyid.as_str();

        let root_cert_pem_path = Path::new("./Apple_App_Attestation_Root_CA.pem");
        let root_cert_pem = fs::read(root_cert_pem_path).expect("failed to read root pem");


        let result = match app_attest_api::verify_attestation(
            attestationObject_str,
            challenge_str,
            AppID,
            keyid_str,
            &root_cert_pem
        ) {
            Ok(_) => {
                true
            },
            Err(e) => {
                println!("AppAttestError: {:?}", e);
                false
            }
        };

        let info = VerifyAttestationObjectResponse {
            result: result
        };

        Ok(Response::new(info))
    }


}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let origin = "0.0.0.0:50051".parse()?;
    let myAdder = MyAdder {};
    let service = AppAttestServer::with_interceptor(myAdder, intercept);

    println!("server is listening on {}", origin);

    Server::builder()
        .add_service(service)
        .serve(origin)
        .await?;

    Ok(())
}

