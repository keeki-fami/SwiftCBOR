import SwiftUI
import Security
import CryptoKit
import DeviceCheck

import GRPCNIOTransportHTTP2
import GRPCCore
import SwiftProtobuf


struct ContentView: View {
    @State var appAttestManager = AppAttestManager()
    
    var body: some View {
        VStack {
            Group {
                TextField("num1", text: $appAttestManager.num1)
                TextField("num2", text: $appAttestManager.num2)
            }
            .disabled(appAttestManager.nowPhase.rawValue >= 3 ? false : true)
            
            Button("genkey") {
                Task {
                    do {
                        try await appAttestManager.generateKey()
                    } catch {
                        print("error: \(error)")
                    }
                }
            }
            Button("Attestation") {
                appAttestManager.attestation()
            }
            .disabled((appAttestManager.nowPhase.rawValue >= 2) ? false : true)
            Button("RPC") {
                appAttestManager.assertion()
            }
            .disabled(appAttestManager.nowPhase.rawValue >= 3 ? false : true)
        }
    }
}

enum AppAttestManagerError: LocalizedError {
    case NotSupported
    case NotNumber
    case KeyNotFound
    
    var errorMessage: String {
        switch self {
        case .NotSupported:
            return "このデバイスは対応していません"
        case .NotNumber:
            return "数字を入力してください"
        case .KeyNotFound:
            return "keyidが見つかりません"
        default:
            return ""
        }
        
    }
}

enum AppAttestPhase: Int {
    case phase1_genkey = 1
    case phase2_attestation = 2
    case phase3_rpc = 3
}

@Observable
class AppAttestManager {
    var num1: String = "0"
    var num2: String = "0"
    var nowPhase: AppAttestPhase = .phase1_genkey
    private var service = DCAppAttestService.shared
    
    let keyIdkey = "keyId"
    
    func generateKey() async throws {
        guard service.isSupported else {
            print("not support")
            throw AppAttestManagerError.NotSupported
        }
        let keyId = try await service.generateKey()
        
        // TODO: キーチェーンに保存する。
        UserDefaults.standard.set(keyId, forKey: keyIdkey)
        print("keyid: \(keyId)")
        nowPhase = .phase2_attestation
        print(nowPhase, (nowPhase.rawValue >= 2))
    }
    
    
    func attestation() {
        // keyidの取得
        guard let key = UserDefaults.standard.string(forKey: keyIdkey) else {
            print("cannot get key3")
            return
        }
        print("get key")
        // challengeの取得
        Task {
            do {
                print("get try attest")
                try await withGRPCClient(
                    transport: .http2NIOTS(
                        target: .ipv4(address: "100.97.254.108", port: 50051),
                        transportSecurity: .plaintext
                        )
                    ) { client in
                        let challenge = Appattest_AppAttest.Client(wrapping: client)
                        let response = try await challenge.challenge(request: ClientRequest(message: Google_Protobuf_Empty()))
                        
//                        let clientDataHash: Data = response.challenge
                        let clientDataHash: Data = Data(SHA256.hash(data: response.challenge))
//                        let client_base64 = clientDataHash.base64EncodedString()
//                        print("clientbase64: \(client_base64)")
//                        let digest = SHA256.hash(data: clientDataHash)
                        
                        // generateKeyメソッドで生成した鍵の有効性をAppleに証明してもらう。（AppAttest）
                        let attestData = try await service.attestKey(key, clientDataHash: clientDataHash).base64EncodedString()
                        print("attestData: \(attestData)")
                        
                        let verifyResponse = try await challenge.verifyAttestationObject(.with {$0.attestationObject = attestData; $0.keyid = key})
                        
                        if verifyResponse.result {
                            print("OK")
                        } else {
                            print("ERROR")
                        }
                    }
            } catch {
                print("error: \(error)")
            }
        }
    }
    
    func assertion() {
        
    }
}

#Preview {
    ContentView()
}
