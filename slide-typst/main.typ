// App Attest 紹介スライド (約5分)
// ビルド: typst compile main.typ  /  プレビュー: typst watch main.typ

#let accent = rgb("#0A84FF")
#let ink = rgb("#1C1C1E")
#let sub = rgb("#6E6E73")
#let soft = rgb("#F2F2F7")
#let danger = rgb("#FF453A")
#let ok = rgb("#30D158")

#set document(title: "App Attest で本物のアプリだけを通す")
#set page(
  width: 32cm,
  height: 18cm,
  margin: (x: 1.8cm, top: 1.4cm, bottom: 1.6cm),
  fill: white,
)
#set text(font: ("Hiragino Sans", "Hiragino Kaku Gothic ProN"), size: 22pt, fill: ink, lang: "ja")
#set par(leading: 0.7em)
#show raw: set text(font: ("Menlo", "Hiragino Sans"))
#show raw.where(block: false): set text(size: 0.85em)
#show raw.where(block: true): it => block(
  fill: soft, inset: 14pt, radius: 8pt, width: 100%, it,
)
#set list(marker: ([•], [–]), spacing: 0.75em)

// ---------- helpers ----------
#let page-no = context {
  let n = counter(page).get().first()
  let total = counter(page).final().first()
  text(size: 12pt, fill: sub)[#n / #total]
}

// refs: 参考リンク（左下に表示）
#let slide(title: none, refs: (), body) = {
  let ref-rows = refs.len()
  set page(
    margin: (x: 1.8cm, top: 1.4cm, bottom: 1.6cm + 0.4cm * ref-rows),
    footer-descent: 20%,
    footer: grid(
      columns: (1fr, auto),
      align: (left + bottom, right + bottom),
      {
        set text(size: 9pt, fill: sub)
        if refs.len() > 0 {
          [参考:]
          linebreak()
          grid(
            columns: 1,
            column-gutter: 1.2em,
            row-gutter: 0.3em,
            ..refs.map(r => link(r)),
          )
        }
      },
      page-no,
    ),
  )
  if title != none {
    block(below: 0.9em)[
      #text(size: 34pt, weight: "bold")[#title]
      #v(-0.4em)
      #line(length: 3.5cm, stroke: 4pt + accent)
    ]
  }
  body
  pagebreak(weak: true)
}

#let box-node(body, fill: soft, stroke: none, w: auto) = box(
  fill: fill, stroke: stroke, inset: (x: 14pt, y: 10pt), radius: 8pt, width: w,
  align(center, body),
)
#let arrow(label: none) = box(width: auto, align(center)[
  #if label != none { text(size: 13pt, fill: sub)[#label] ; linebreak() }
  #text(size: 26pt, fill: accent)[→]
])

#let apple-intro = "https://developer.apple.com/documentation/devicecheck/establishing-your-app-s-integrity"
#let apple-validate = "https://developer.apple.com/documentation/devicecheck/validating-apps-that-connect-to-your-server"
#let apple-service = "https://developer.apple.com/documentation/devicecheck/dcappattestservice"
#let apple-guide-ja = "https://developer.apple.com/jp/documentation/devicecheck/attestation-object-validation-guide"
#let lib-node = "https://github.com/uebelack/node-app-attest"
#let lib-rust = "https://crates.io/crates/appattest"
#let lib-swift = "https://github.com/iansampson/AppAttest"

// =====================================================================
// 1. タイトル
#slide[
  #v(1fr)
  #text(size: 20pt, fill: accent, weight: "bold")[DeviceCheck / App Attest]
  #v(-0.2em)
  #text(size: 50pt, weight: "bold")[App Attest で\ 「本物のアプリ」だけを通す]
  #v(0.6em)
  #text(size: 20pt, fill: sub)[改竄アプリ・非正規クライアントからのリクエストを拒否する]
  #v(1fr)
]

// 2. 知ってますか？
#slide[
  #v(1fr)
  #align(center)[
    #text(size: 60pt, weight: "bold")[App Attest、\ 知ってますか？]
    #v(0.8em)
    #text(fill: sub)[Apple が iOS 14 から提供しているアプリの真正性検証の仕組み]
  ]
  #v(1fr)
]

// 3. 攻撃の種類
#slide(title: "攻撃の種類（例: ゲームサーバ）")[
  #grid(
    columns: (1fr, 1fr),
    gutter: 28pt,
    box-node(w: 100%, stroke: 2pt + danger, fill: white)[
      #align(left)[
        #text(size: 24pt, weight: "bold", fill: danger)[① 改竄したアプリ]
        #v(0.3em)
        #set text(size: 19pt)
        - アプリバイナリを書き換えて再署名
        - スコア・所持アイテムを改竄して送信
        - チェックをスキップする処理を注入
      ]
    ],
    box-node(w: 100%, stroke: 2pt + danger, fill: white)[
      #align(left)[
        #text(size: 24pt, weight: "bold", fill: danger)[② 正規アプリ以外から]
        #v(0.3em)
        #set text(size: 19pt)
        - API を解析して CLI ツール / スクリプトから直接叩く
        - ボットで大量にリクエスト
        - そもそも *アプリバイナリを持っていない*
      ]
    ],
  )
  #v(1em)
  #align(center, text(fill: sub)[
    どちらも「リクエストの中身」だけ見ても正規アプリと見分けにくい
  ])
]

// 4. App Attest とは
#slide(title: "App Attest とは", refs: (apple-intro, apple-service))[
  #box-node(w: 100%, fill: soft)[
    #text(size: 24pt)[
      サーバが受け取ったリクエストが\
      *正規のアプリインスタンス* から来たものかを検証する
    ]
  ]
  #v(0.5em)
  #set text(size: 20pt)
  - DeviceCheck フレームワークの `DCAppAttestService` が提供
  - 鍵ペアを *Secure Enclave* 内で生成
    - 秘密鍵はどのプロセスからも直接読み出し・変更できない
  - Apple がその鍵を「正規アプリのもの」と証明（Attestation）
  - 以後のリクエストはその鍵で署名（Assertion）
  - 検証はアプリではなく *サーバ* が行う（アプリ自身の判定は改竄され得る）
]

// 5. 流れ
#slide(title: "流れ: GenKey → Attestation → Assertion", refs: (apple-intro,))[
  #v(0.4em)
  #align(center, grid(
    columns: 5,
    align: horizon,
    column-gutter: 10pt,
    box-node(w: 7.6cm)[
      #text(weight: "bold")[GenKey] \
      #text(size: 16pt)[`generateKey`] \
      #text(size: 15pt, fill: sub)[Secure Enclave で鍵生成\ → keyId を保存]
    ],
    arrow(),
    box-node(w: 7.6cm)[
      #text(weight: "bold")[Attestation] \
      #text(size: 16pt)[`attestKey`] \
      #text(size: 15pt, fill: sub)[Apple が鍵を証明\ → サーバが検証・公開鍵を保存]
    ],
    arrow(),
    box-node(w: 7.6cm)[
      #text(weight: "bold")[Assertion] \
      #text(size: 16pt)[`generateAssertion`] \
      #text(size: 15pt, fill: sub)[リクエストに署名\ → サーバが公開鍵で検証]
    ],
  ))
  #v(1em)
  - Attestation は鍵ごとに *最初の1回*（重い）
  - Assertion は重要なリクエストのたびに（軽い）
  - どちらもサーバ発行の *一回限りのランダムな challenge*（16 byte 以上）を含めて、リプレイ攻撃を防ぐ
]

// 6. どんな攻撃を防げるか
#slide(title: "紹介した攻撃をどう防ぐか", refs: (apple-intro, apple-validate))[
  #grid(
    columns: (1fr, 1fr),
    gutter: 28pt,
    box-node(w: 100%, stroke: 2pt + ok, fill: white)[
      #align(left)[
        #text(size: 24pt, weight: "bold")[① 改竄したアプリ]
        #v(0.2em)
        #text(size: 19pt)[
          - Attestation に App ID（Team ID + Bundle ID）のハッシュが入る
          - 正規アプリとして証明されない鍵は登録できない
          - → 改竄アプリからの登録・リクエストを拒否
        ]
      ]
    ],
    box-node(w: 100%, stroke: 2pt + ok, fill: white)[
      #align(left)[
        #text(size: 24pt, weight: "bold")[② CLI ツール等]
        #v(0.2em)
        #text(size: 19pt)[
          - Secure Enclave の秘密鍵がないので Assertion の署名を作れない
          - challenge は一回限り → 正規の通信を録って再送してもダメ
          - → 署名のないリクエストを拒否
        ]
      ]
    ],
  )
  #v(0.8em)
  #text(size: 17pt, fill: sub)[
    ※ 非対応デバイスもあるので `isSupported` を確認。Apple はリスク判定の材料として Fraud metric（receipt）も提供
  ]
]

// 7. 実装: クライアント
#slide(title: "実装: クライアント", refs: (apple-intro, apple-service))[
  #grid(
    columns: (1.25fr, 1fr),
    gutter: 24pt,
    [
      #set text(size: 13pt)
      ```swift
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
      ```
    ],
    [
      #text(size: 20pt)[
        主役は2つの API
        - `attestKey`
        - `generateAssertion`

        #v(0.4em)
        ほかに必要なもの
        - サーバから challenge を取得
        - SHA256 でハッシュ（CryptoKit）
        - keyId の永続化\
          （再取得手段がない）
      ]
      #v(0.6em)
      #text(size: 18pt, fill: accent, weight: "bold")[→ クライアントはシンプル]
    ],
  )
]

// 8. 実装: サーバ
#slide(title: "実装: サーバ ── 大変", refs: (apple-validate, apple-guide-ja, lib-node, lib-rust, lib-swift))[
  #grid(
    columns: (1.1fr, 1fr),
    gutter: 28pt,
    [
      #text(size: 17pt)[
        Apple は検証用 API を *提供していない* → 自前で検証\
        Attestation の検証だけでもこれだけある:
        #set enum(spacing: 0.45em)
        + x5c の証明書チェーンを App Attest Root CA で検証
        + nonce = SHA256(authData ‖ SHA256(challenge)) を照合
        + 公開鍵の SHA256 と keyId を照合
        + RP ID と SHA256(App ID) を照合
        + counter = 0、aaguid（develop / 本番）を確認
        + credentialId と keyId を照合 …
      ]
    ],
    [
      #text(size: 17pt)[
        *手順は Apple のガイドにある*\
        #text(size: 15pt, fill: sub)[Attestation Object Validation Guide（日本語版あり）]

        #v(0.5em)
        *3rd party 実装もある*
        - JS: `node-app-attest`
        - Rust: `appattest` crate
        - Swift: `AppAttest`

        #v(0.3em)
        #box-node(fill: rgb("#FFF4E5"), w: 100%)[
          #text(size: 17pt)[
            検証結果 = アプリの真正性そのもの\
            *ライブラリの中身は要確認*
          ]
        ]
      ]
    ],
  )
]

// 9. Demo
#slide(title: "Demo")[
  #v(0.6em)
  #align(center, grid(
    columns: 3,
    align: horizon,
    column-gutter: 16pt,
    box-node(w: 9cm)[
      #text(weight: "bold")[iOS アプリ] \
      #text(size: 16pt, fill: sub)[SwiftUI\ DCAppAttestService]
    ],
    box(align(center)[
      #text(size: 14pt, fill: sub)[gRPC] \
      #text(size: 26pt, fill: accent)[⇄]
    ]),
    box-node(w: 9cm)[
      #text(weight: "bold")[検証サーバ] \
      #text(size: 16pt, fill: sub)[Rust (tonic)\ appattest crate]
    ],
  ))
  #v(1em)
  + genkey: 鍵を生成
  + Attestation: challenge を取得 → `attestKey` → サーバで検証して公開鍵を保存
  + RPC: `Adder`（足し算）を Assertion 付きで呼ぶ → interceptor で検証してから実行
]

// 10. 今後の展望
#slide(title: "今後の展望")[
  #text(size: 22pt)[
    APIキーを管理した *中間サーバ* が、クライアントを Attestation できる構成にしたい
  ]
  #v(1em)
  #align(center, grid(
    columns: 5,
    align: horizon,
    column-gutter: 10pt,
    box-node(w: 6.4cm)[
      #text(weight: "bold")[アプリ] \
      #text(size: 15pt, fill: sub)[APIキーを持たない]
    ],
    arrow(label: "Assertion"),
    box-node(w: 7.4cm, stroke: 2pt + accent, fill: white)[
      #text(weight: "bold")[中間サーバ] \
      #text(size: 15pt, fill: sub)[App Attest で検証\ APIキーを保管]
    ],
    arrow(label: "APIキー"),
    box-node(w: 6.4cm)[
      #text(weight: "bold")[外部 API] \
      #text(size: 15pt, fill: sub)[LLM / 有料API など]
    ],
  ))
  #v(1em)
  - アプリに APIキーを埋め込まない
  - 正規アプリからのリクエストだけを外部 API に中継できる
]

// 11. まとめ
#slide(title: "まとめ", refs: (apple-intro, apple-validate))[
  - App Attest = *正規アプリインスタンス* からのリクエストかをサーバで判定
  - 改竄アプリ・CLIツールからのリクエストを拒否できる
  - クライアント: `attestKey` / `generateAssertion` でシンプル
  - サーバ: 検証は自前 or 3rd party。*中身を確認して* 使う
  #v(1fr)
  #align(center, text(size: 40pt, weight: "bold")[ありがとうございました])
  #v(1fr)
]
