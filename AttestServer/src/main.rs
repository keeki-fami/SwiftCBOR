mod proto_module {
    tonic::include_proto!("appattest");
}

use appattest::attestation;
use proto_module::{
    app_attest_server::{AppAttest,AppAttestServer},
    AdderRequest, AdderResponse, ChallengeResponse, VerifyAttestationObjectRequest, VerifyAttestationObjectResponse
};

use tonic::{transport::Server, Request, Response, Status, service::Interceptor, codegen::InterceptedService};
// use AttestServer::app_attest_api::*;
use AttestServer::app_attest_api::*;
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
        let challenge = generateChallenge();

        let path = Path::new("./challenge.txt");
        fs::write("challenge.txt", &challenge).expect("fail to write challenge");
        println!("challenge: {:?}", challenge);
        let response = ChallengeResponse {
            challenge: challenge
        };
        Ok(Response::new(response))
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


        let result = match verify_attestation(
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

