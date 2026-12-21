import SwiftUI
import Security
import CryptoKit
import DeviceCheck

import GRPCNIOTransportHTTP2
import GRPCCore
import SwiftProtobuf

import SwiftCBOR


struct ContentView: View {
    @State var appAttestManager = AppAttestManager()
    
    var body: some View {
        VStack {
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
                
                if let ans = appAttestManager.ans {
                    Text("ans: \(ans)")
                }
                if let result = appAttestManager.assertionResult {
                    Text(result ? "success" : "failure")
                }
            }
            
            List {
                ForEach(appAttestManager.objectInfo, id: \.id) { info in
                    VStack {
                        Text("\(info.name)")
                        if let data = info.data {
                            Text("\(String(describing: info.data))")
                        }
                    }
                    .border(.black)
                }
            }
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

//case unsignedInt(UInt64)
//case negativeInt(UInt64)
//case byteString([UInt8])
//case utf8String(String)
//case array([CBOR])
//case map([CBOR : CBOR])
//case tagged(Tag, CBOR)
//case simple(UInt8)
//case boolean(Bool)
//case null
//case undefined
//case half(Float32)
//case float(Float32)
//case double(Float64)
//case `break`
extension CBOR {
//    func parser() -> CBORStringInfo {
//        var strInfo = CBORStringInfo()
//        var formattedText = ""
//        switch self {
//        case .unsignedInt(let num):
//            formattedText = String(num)+"\n"
//        case .negativeInt(let num):
//            formattedText = String(num)+"\n"
//        case .byteString(let byte):
//            formattedText = "\(byte)\n"
//        case .utf8String(let str):
//            formattedText = str
//        case .array(let arr):
//            for a in arr {
//                let result = a.formatter()
//                formattedText += result+","
//            }
//            formattedText += "\n"
//        case .map(let dic):
//            for (key, value) in dic {
//                formattedText += "\(key): \(value)\n"
//            }
//
//        default:
//            formattedText = "unimplemented"
//            
//            //        case .tagged:
//            //        case .simple:
//            //        case .boolean:
//            //        case .null:
//            //        case .undefined:
//            //        case .half:
//            //        case .float:
//            //        case .double:
//            //        case .`break`:
//            //
//            //        case .date(_):
//            //            <#code#>
//            //
//        }
//    }
    struct CBORStringInfo {
        var string: String = ""
        var childlen: [CBORStringInfo] = []
        init() {
            
        }
        
        func parser() {
            
        }
    }
    func formatter() -> String {
        var formattedText: String = ""
        switch self {
        case .unsignedInt(let num):
            formattedText = String(num)+"\n"
        case .negativeInt(let num):
            formattedText = String(num)+"\n"
        case .byteString(let byte):
            formattedText = "\(byte)\n"
        case .utf8String(let str):
            formattedText = str
        case .array(let arr):
            for a in arr {
                let result = a.formatter()
                formattedText += result+","
            }
            formattedText += "\n"
        case .map(let dic):
            for (key, value) in dic {
                formattedText += "\(key): \(value)\n"
            }

        default:
            formattedText = "unimplemented"
            
            //        case .tagged:
            //        case .simple:
            //        case .boolean:
            //        case .null:
            //        case .undefined:
            //        case .half:
            //        case .float:
            //        case .double:
            //        case .`break`:
            //
            //        case .date(_):
            //            <#code#>
            //
        }
        print("formattedText: \(formattedText)")
        return formattedText
    }
}

enum AppAttestPhase: Int {
    case phase1_genkey = 1
    case phase2_attestation = 2
    case phase3_rpc = 3
}

struct ObjectInfo: Identifiable {
    var id: UUID
    var name: String
    var data: CBOR?
}

@Observable
class AppAttestManager {
    var num1: String = "0"
    var num2: String = "0"
    var nowPhase: AppAttestPhase = .phase1_genkey
    private var service = DCAppAttestService.shared
    var assertionResult: Bool? = nil
    var ans: String? = nil
    
    let keyIdkey = "keyId"
    
    var objectInfo: [ObjectInfo] = .init()
    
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
    
//    let appattestInterceptor = AppAttestInterceptor()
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
                        ),
//                        interceptorPipeline: [
//                            .apply(appattestInterceptor, to: .services([Appattest_AppAttest.descriptor]))
//                        ]
                    ) { client in
                        let challenge = Appattest_AppAttest.Client(wrapping: client)
                        let response = try await challenge.challenge(request: ClientRequest(message: Google_Protobuf_Empty()))
                        
//                        let clientDataHash: Data = response.challenge
                        let clientDataHash: Data = Data(SHA256.hash(data: response.challenge))
//                        let client_base64 = clientDataHash.base64EncodedString()
//                        print("clientbase64: \(client_base64)")
//                        let digest = SHA256.hash(data: clientDataHash)
                        
                        // generateKeyメソッドで生成した鍵の有効性をAppleに証明しても
                        let attestData = try await service.attestKey(key, clientDataHash: clientDataHash)
                        let decode = try CBOR.decode([UInt8](attestData))
                        
                        objectInfo.append(
                            ObjectInfo(id: UUID(), name: "Attestation Data", data: decode)
                        )
                        
                        
                        let verifyResponse = try await challenge.verifyAttestationObject(.with {$0.attestationObject = attestData.base64EncodedString(); $0.keyid = key})
                        
                        if verifyResponse.result {
                            print("OK")
                            nowPhase = .phase3_rpc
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
        guard let key = UserDefaults.standard.string(forKey: keyIdkey) else {
            print("cannot get key3")
            return
        }
        Task {
            do {
                print("get try assertion")
                try await withGRPCClient(
                    transport: .http2NIOTS(
                        target: .ipv4(address: "100.97.254.108", port: 50051),
                        transportSecurity: .plaintext
                        ),
//                        interceptorPipeline: [
//                            .apply(appattestInterceptor, to: .services([Appattest_AppAttest.descriptor]))
//                        ]
                    ) { client in
                        let appattestClient = Appattest_AppAttest.Client(wrapping: client)
                        let response = try await appattestClient.challenge(request: ClientRequest(message: Google_Protobuf_Empty()))
                        
//                        let clientDataHash: Data = response.challenge
                        let challengeStr = String(data: response.challenge, encoding: .utf8)!
                        let clientData = try JSONEncoder().encode(["data": "value", "challenge": challengeStr])
                        let clientDataHash = Data(SHA256.hash(data: clientData))

                        let attestData = try await service.generateAssertion(key, clientDataHash: clientDataHash)
                        let decode = try CBOR.decode([UInt8](attestData))
                        objectInfo.append(
                            ObjectInfo(
                                id: UUID(),
                                name: "Assertion",
                                data: decode
                            )
                        )

                        let res = try await appattestClient.verifyAssertion(.with{
                            $0.userData = clientData
                            $0.attestationObject = attestData.base64EncodedString()
                            $0.keyid = key
                            // $0.challenge
                        })
                        
                        if res.result {
                            assertionResult = true
                            guard let n1 = Int32(num1), let n2 = Int32(num2) else {
                                return
                            }
                            let res = try await appattestClient.adder(.with{
                                $0.num1=n1;
                                $0.num2=n2;
                            })
                            self.ans = String(res.ans)
                            print("res: \(res.ans)")
                        } else {
                            assertionResult = false
                        }
                        
                        
                    }
            } catch {
                print("error: \(error)")
            }
        }
        
    }
}

//final class AppAttestInterceptor: ClientInterceptor, Sendable {
//    init(service: DCAppAttestService) {
//        self.service = service
//    }
//    let service: DCAppAttestService
//    let key:
//    func intercept<Input, Output>(request: GRPCCore.StreamingClientRequest<Input>, context: GRPCCore.ClientContext, next: @concurrent (GRPCCore.StreamingClientRequest<Input>, GRPCCore.ClientContext) async throws -> GRPCCore.StreamingClientResponse<Output>) async throws -> GRPCCore.StreamingClientResponse<Output> where Input : Sendable, Output : Sendable {
//        guard let key = UserDefaults.standard.string(forKey: keyIdkey) else {
//            print("cannot get key3")
//            return
//        }
//        print("get key")
//        // challengeの取得
//        Task {
//            do {
//                print("get try attest")
//                try await withGRPCClient(
//                    transport: .http2NIOTS(
//                        target: .ipv4(address: "100.97.254.108", port: 50051),
//                        transportSecurity: .plaintext
//                        ),
//                        interceptorPipeline: [
//                            .apply(appattestInterceptor, to: .services([Appattest_AppAttest.descriptor]))
//                        ]
//                    ) { client in
//                        let challenge = Appattest_AppAttest.Client(wrapping: client)
//                        let response = try await challenge.challenge(request: ClientRequest(message: Google_Protobuf_Empty()))
//                        
////                        let clientDataHash: Data = response.challenge
//                        let clientDataHash: Data = Data(SHA256.hash(data: response.challenge))
////                        let client_base64 = clientDataHash.base64EncodedString()
////                        print("clientbase64: \(client_base64)")
////                        let digest = SHA256.hash(data: clientDataHash)
//                        
//                        // generateKeyメソッドで生成した鍵の有効性をAppleに証明してもらう。（AppAttest）
//                        let attestData = try await service.attestKey(key, clientDataHash: clientDataHash).base64EncodedString()
//                        print("attestData: \(attestData)")
//                        
//                        let verifyResponse = try await challenge.verifyAttestationObject(.with {$0.attestationObject = attestData; $0.keyid = key})
//                        
//                        if verifyResponse.result {
//                            print("OK")
//                        } else {
//                            print("ERROR")
//                        }
//                    }
//            } catch {
//                print("error: \(error)")
//            }
//        }
//    }
//}

#Preview {
    ContentView()
}
