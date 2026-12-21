import SlideKit
import SwiftUI

// MARK: - 1. タイトル

@Slide
struct TitleSlide: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 36) {
            Text("DeviceCheck / App Attest")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(Palette.accent)
            Text("App Attest で\n「本物のアプリ」だけを通す")
                .font(.system(size: 110, weight: .bold))
                .lineSpacing(10)
            Text("改竄アプリ・非正規クライアントからのリクエストを拒否する")
                .font(.system(size: 40))
                .foregroundStyle(Palette.sub)
        }
        .padding(120)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    var shouldHideIndex: Bool { true }

    var script: String {
        "App Attest の話をします。5分くらいです。"
    }
}

// MARK: - 2. 知ってますか？

@Slide
struct QuestionSlide: View {
    var body: some View {
        VStack(spacing: 48) {
            Text("App Attest、\n知ってますか？")
                .font(.system(size: 130, weight: .bold))
                .multilineTextAlignment(.center)
            Text("Apple が iOS 14 から提供している、アプリの真正性検証の仕組み")
                .font(.system(size: 40))
                .foregroundStyle(Palette.sub)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var script: String {
        "App Attest を知っている人、使ったことがある人はどれくらいいますか？"
    }
}

// MARK: - 3. 攻撃の種類

@Slide
struct AttackSlide: View {

    enum SlidePhase: Int, PhasedState {
        case initial, nonApp
    }

    @Phase var phase: SlidePhase

    var body: some View {
        HeaderSlide("攻撃の種類（例: ゲームサーバ）") {
            HStack(alignment: .top, spacing: 48) {
                Card(fill: .white, stroke: Palette.danger) {
                    VStack(alignment: .leading, spacing: 24) {
                        Text("① 改竄したアプリ")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundStyle(Palette.danger)
                        Item("アプリバイナリを書き換えて再署名")
                        Item("スコア・所持アイテムを改竄して送信")
                        Item("チェックをスキップする処理を注入")
                    }
                }
                Card(fill: .white, stroke: Palette.danger) {
                    VStack(alignment: .leading, spacing: 24) {
                        Text("② 正規アプリ以外から")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundStyle(Palette.danger)
                        Item("API を解析して CLI ツール / スクリプトから直接叩く")
                        Item("ボットで大量にリクエスト")
                        Item("そもそも **アプリバイナリを持っていない**")
                    }
                }
                .opacity(phase.isAfter(.nonApp) ? 1 : 0)
            }
            .font(.system(size: 36))

            Text("どちらも「リクエストの中身」だけ見ても正規アプリと見分けにくい")
                .foregroundStyle(Palette.sub)
                .frame(maxWidth: .infinity)
                .opacity(phase.isAfter(.nonApp) ? 1 : 0)
        }
    }

    var script: String {
        switch phase {
        case .initial:
            "ゲームのサーバを例にします。1つ目は改竄したアプリ。バイナリを書き換えてスコアを不正に送るようなケースです。"
        case .nonApp:
            "2つ目はアプリ以外からのリクエスト。通信を解析して CLI ツールなどから API を直接叩くケースです。どちらもリクエストの中身だけでは見分けにくいです。"
        }
    }
}

// MARK: - 4. App Attest とは

@Slide
struct WhatIsAppAttestSlide: View {
    var body: some View {
        HeaderSlide("App Attest とは") {
            Card {
                Text("サーバが受け取ったリクエストが\n**正規のアプリインスタンス** から来たものかを検証する")
                    .font(.system(size: 48))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }
            Item("DeviceCheck フレームワークの `DCAppAttestService` が提供")
            Item("鍵ペアを **Secure Enclave** 内で生成") {
                Item("秘密鍵はどのプロセスからも直接読み出し・変更できない")
            }
            Item("Apple がその鍵を「正規アプリのもの」と証明（Attestation）")
            Item("以後のリクエストはその鍵で署名（Assertion）")
            Item("検証はアプリではなく **サーバ** が行う（アプリ自身の判定は改竄され得る）")
        }
        .references(Ref.establishing, Ref.service)
    }

    var script: String {
        "App Attest は、リクエストが正規のアプリインスタンスから来たかをサーバが検証するための仕組みです。鍵は Secure Enclave で生成され、Apple がその鍵を証明します。大事なのは、検証はサーバでやるということです。"
    }
}

// MARK: - 5. 流れ

@Slide
struct FlowSlide: View {
    var body: some View {
        HeaderSlide("流れ: GenKey → Attestation → Assertion") {
            HStack(spacing: 24) {
                Node(title: "GenKey", api: "generateKey", detail: "Secure Enclave で鍵生成\n→ keyId を保存")
                Arrow()
                Node(title: "Attestation", api: "attestKey", detail: "Apple が鍵を証明\n→ サーバが検証・公開鍵を保存")
                Arrow()
                Node(title: "Assertion", api: "generateAssertion", detail: "リクエストに署名\n→ サーバが公開鍵で検証")
            }
            VStack(alignment: .leading, spacing: 24) {
                Item("Attestation は鍵ごとに **最初の1回**（重い）")
                Item("Assertion は重要なリクエストのたびに（軽い）")
                Item("どちらもサーバ発行の **一回限りのランダムな challenge**（16 byte 以上）を含めて、リプレイ攻撃を防ぐ")
            }
        }
        .references(Ref.establishing)
    }

    var script: String {
        "流れは3段階です。鍵を作って、Apple に証明してもらって、以後はその鍵で署名する。どの段階でもサーバが発行した一回限りの challenge を使います。"
    }
}

// MARK: - 6. どう防ぐか

@Slide
struct DefenseSlide: View {
    var body: some View {
        HeaderSlide("紹介した攻撃をどう防ぐか") {
            HStack(alignment: .top, spacing: 48) {
                Card(fill: .white, stroke: Palette.ok) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("① 改竄したアプリ")
                            .font(.system(size: 46, weight: .bold))
                        Item("Attestation に App ID（Team ID + Bundle ID）のハッシュが入る")
                        Item("正規アプリとして証明されない鍵は登録できない")
                        Item("→ 改竄アプリからの登録・リクエストを拒否")
                    }
                }
                Card(fill: .white, stroke: Palette.ok) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("② CLI ツール等")
                            .font(.system(size: 46, weight: .bold))
                        Item("Secure Enclave の秘密鍵がないので Assertion の署名を作れない")
                        Item("challenge は一回限り → 正規の通信を録って再送してもダメ")
                        Item("→ 署名のないリクエストを拒否")
                    }
                }
            }
            .font(.system(size: 34))

            Text("※ 非対応デバイスもあるので `isSupported` を確認。Apple はリスク判定の材料として Fraud metric（receipt）も提供")
                .font(.system(size: 30))
                .foregroundStyle(Palette.sub)
        }
        .references(Ref.establishing, Ref.validating)
    }

    var script: String {
        "改竄アプリは Apple の証明が通らないので鍵を登録できません。CLI ツールは Secure Enclave の鍵を持っていないので署名が作れず、challenge が一回限りなのでリプレイもできません。"
    }
}
