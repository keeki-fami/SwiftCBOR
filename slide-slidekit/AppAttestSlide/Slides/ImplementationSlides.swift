import SlideKit
import SwiftUI

// MARK: - 7. 実装: クライアント

@Slide
struct ClientImplementationSlide: View {
    var body: some View {
        HeaderSlide("実装: クライアント") {
            HStack(alignment: .top, spacing: 56) {
                Code("""
                    let service = DCAppAttestService.shared
                    guard service.isSupported else { return }

                    // GenKey: keyId は自分で保存しておく
                    let keyId = try await service.generateKey()

                    // Attestation（初回）
                    let hash = Data(SHA256.hash(data: challenge))
                    let attestation = try await service.attestKey(
                        keyId, clientDataHash: hash)

                    // Assertion（リクエストごと、新しい challenge を含める）
                    let assertion = try await service.generateAssertion(
                        keyId, clientDataHash: requestHash)
                    """, syntaxHighlighter: .presentation(fontSize: 26))
                    .lineSpacing(8)
                    .padding(32)
                    .fixedSize()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.soft, in: RoundedRectangle(cornerRadius: 20))

                VStack(alignment: .leading, spacing: 22) {
                    Text("主役は2つの API")
                    Item(label: { mono("attestKey") })
                    Item(label: { mono("generateAssertion") })
                    Text("ほかに必要なもの")
                        .padding(.top, 20)
                    Item("サーバから challenge を取得")
                    Item("SHA256 でハッシュ（CryptoKit）")
                    Item("keyId の永続化（再取得手段がない）")
                    Text("→ クライアントはシンプル")
                        .fontWeight(.bold)
                        .foregroundStyle(Palette.accent)
                        .padding(.top, 16)
                }
                .font(.system(size: 36))
                .frame(width: 640, alignment: .leading)
            }
        }
        .references(Ref.establishing, Ref.service)
    }

    var script: String {
        "クライアントはシンプルです。主役は attestKey と generateAssertion の2つ。あとは challenge の取得、SHA256 のハッシュ、keyId の保存くらいです。"
    }
}

// MARK: - 8. 実装: サーバ

@Slide
struct ServerImplementationSlide: View {
    var body: some View {
        HeaderSlide("実装: サーバ ── 大変") {
            HStack(alignment: .top, spacing: 64) {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Apple は検証用 API を **提供していない** → 自前で検証")
                    Text("Attestation の検証だけでもこれだけある:")
                    Group {
                        Item("x5c の証明書チェーンを App Attest Root CA で検証", accessory: 1)
                        Item("nonce = SHA256(authData ‖ SHA256(challenge)) を照合", accessory: 2)
                        Item("公開鍵の SHA256 と keyId を照合", accessory: 3)
                        Item("RP ID と SHA256(App ID) を照合", accessory: 4)
                        Item("counter = 0、aaguid（develop / 本番）を確認", accessory: 5)
                        Item("credentialId と keyId を照合 …", accessory: 6)
                    }
                    .font(.system(size: 30))
                }
                .font(.system(size: 32))
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 18) {
                    Text("手順は Apple のガイドにある").fontWeight(.bold)
                    Text("Attestation Object Validation Guide（日本語版あり）")
                        .font(.system(size: 26))
                        .foregroundStyle(Palette.sub)
                    Text("3rd party 実装もある").fontWeight(.bold)
                        .padding(.top, 16)
                    Item(label: { Text("JS: ") + mono("node-app-attest") })
                    Item(label: { Text("Rust: ") + mono("appattest") + Text(" crate") })
                    Item(label: { Text("Swift: ") + mono("AppAttest") })
                    Card(fill: Palette.warn) {
                        Text("検証結果 = アプリの真正性そのもの\n**ライブラリの中身は要確認**")
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.top, 12)
                }
                .font(.system(size: 32))
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .references(Ref.validating, Ref.guideJa, Ref.libNode, Ref.libRust, Ref.libSwift)
    }

    var script: String {
        "一方サーバは大変です。Apple は検証 API を提供していないので、ガイドに従って自前で実装する必要があります。各言語に 3rd party のライブラリもありますが、検証結果がそのままアプリの真正性になるので、中身は確認してから使いましょう。"
    }
}

// MARK: - 9. Demo

@Slide
struct DemoSlide: View {
    var body: some View {
        HeaderSlide("Demo") {
            HStack(spacing: 32) {
                Node(title: "iOS アプリ", detail: "SwiftUI\nDCAppAttestService")
                Arrow(label: "gRPC", symbol: "arrow.left.arrow.right")
                Node(title: "検証サーバ", detail: "Rust (tonic)\nappattest crate")
            }
            .padding(.horizontal, 160)

            VStack(alignment: .leading, spacing: 22) {
                Item(accessory: 1, label: { Text("genkey: 鍵を生成") })
                Item(accessory: 2, label: { Text("Attestation: challenge を取得 → ") + mono("attestKey") + Text(" → サーバで検証して公開鍵を保存") })
                Item(accessory: 3, label: { Text("RPC: ") + mono("Adder") + Text("（足し算）を Assertion 付きで呼ぶ → interceptor で検証してから実行") })
            }
        }
    }

    var script: String {
        "では実際に動かしてみます。iOS アプリと Rust のサーバを gRPC でつないでいます。鍵生成、Attestation、そして Assertion 付きの RPC の順に実行します。"
    }
}

// MARK: - 10. 今後の展望

@Slide
struct FutureSlide: View {
    var body: some View {
        HeaderSlide("今後の展望") {
            Text("APIキーを管理した **中間サーバ** が、クライアントを Attestation できる構成にしたい")
            HStack(spacing: 24) {
                Node(title: "アプリ", detail: "APIキーを持たない")
                Arrow(label: "Assertion")
                Node(title: "中間サーバ", detail: "App Attest で検証\nAPIキーを保管", highlighted: true)
                Arrow(label: "APIキー")
                Node(title: "外部 API", detail: "LLM / 有料API など")
            }
            Item("アプリに APIキーを埋め込まない")
            Item("正規アプリからのリクエストだけを外部 API に中継できる")
        }
    }

    var script: String {
        "今後は、APIキーを持つ中間サーバがクライアントを App Attest で検証して、正規アプリのリクエストだけを外部 API に中継する構成を作りたいと考えています。"
    }
}

// MARK: - 11. まとめ

@Slide
struct SummarySlide: View {
    var body: some View {
        HeaderSlide("まとめ") {
            Item("App Attest = **正規アプリインスタンス** からのリクエストかをサーバで判定")
            Item("改竄アプリ・CLIツールからのリクエストを拒否できる")
            Item(label: { Text("クライアント: ") + mono("attestKey") + Text(" / ") + mono("generateAssertion") + Text(" でシンプル") })
            Item("サーバ: 検証は自前 or 3rd party。**中身を確認して** 使う")
            Text("ありがとうございました")
                .font(.system(size: 80, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.top, 60)
        }
        .references(Ref.establishing, Ref.validating)
    }

    var script: String {
        "まとめです。ありがとうございました。"
    }
}
