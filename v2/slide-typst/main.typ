// App Attest 紹介スライド v2 (約5分)
// slide.md「skill(v2)」のスタイルガイドに準拠:
//   - 16:9 (10in × 5.625in)、全ページ白いコンテンツエリア（外周はグレー〜ブルーのグラデーション枠）
//   - Noto Sans JP（未インストール時はヒラギノにフォールバック）
//   - 表紙タイトル 28pt / コンテンツタイトル 20pt / 本文 13-15pt / 注釈 9-11pt
//   - 白テキストはダークブルー等で塗った図形の上のみ
//   - ロゴは表紙と最終スライドのみ（ロゴ画像が用意されたら logo-path に設定する）
// ビルド: typst compile main.typ

// ---------- palette ----------
#let primary = rgb("#2C92D5")
#let dark-blue = rgb("#1B5E8A")
#let light-blue = rgb("#7FB8DB")
#let pale-blue = rgb("#EAF3FB")
#let orange = rgb("#E8913A")
#let green = rgb("#5AAE61")
#let red = rgb("#D45B5B")
#let body-gray = rgb("#333333")
#let sub-gray = rgb("#666666")
#let note-gray = rgb("#999999")

// ロゴ画像のパス（例: "assets/logo_black_Primera.png"）。none の間はロゴを配置しない
#let logo-path = none

#let fonts = ("Noto Sans JP", "Hiragino Sans", "Hiragino Kaku Gothic ProN")

#set document(title: "App Attest で本物のアプリだけを通す")
#set page(
  width: 10in,
  height: 5.625in,
  margin: (x: 0.7in, top: 0.4in, bottom: 0.5in),
  fill: gradient.linear(rgb("#D5DCE3"), light-blue, angle: 25deg),
  // 中央の白いコンテンツエリア（角丸）
  background: place(
    center + horizon,
    rect(width: 10in - 0.36in, height: 5.625in - 0.36in, radius: 10pt, fill: white),
  ),
)
#set text(font: fonts, size: 14pt, fill: body-gray, lang: "ja")
#set par(leading: 0.65em)
#show raw: set text(font: ("Menlo", ..fonts))
#show raw.where(block: false): set text(size: 0.9em, fill: dark-blue)
#show strong: set text(fill: dark-blue)
#set list(marker: (text(fill: primary, weight: "bold", size: 1.2em)[•], text(fill: light-blue)[–]), spacing: 0.7em, body-indent: 0.5em)
#set enum(numbering: n => text(fill: primary, weight: "bold")[#n.], spacing: 0.6em)

// ---------- helpers ----------
#let page-no = context {
  let n = counter(page).get().first()
  let total = counter(page).final().first()
  text(size: 9pt, fill: note-gray)[#n / #total]
}

// refs: 参考リンク（左下に表示）
#let slide(title: none, refs: (), body) = {
  // 参考リンクは白いコンテンツエリア内の左下（安全エリア y ≤ 5.3in）に置く
  let ref-block = if refs.len() > 0 {
    set text(size: 9pt, fill: note-gray)
    set par(leading: 0.4em)
    stack(spacing: 0.4em, [参考:], ..refs.map(r => link(r)))
  }
  set page(
    margin: (x: 0.7in, top: 0.4in, bottom: 0.55in + 0.17in * refs.len()),
    footer: none,
    foreground: {
      if refs.len() > 0 { place(left + bottom, dx: 0.7in, dy: -0.38in, ref-block) }
      place(right + bottom, dx: -0.6in, dy: -0.38in, page-no)
    },
  )
  if title != none {
    block(below: 1.1em)[
      #text(size: 20pt, weight: "bold", fill: dark-blue)[#title]
      #v(-0.55em)
      #line(length: 0.9in, stroke: 2.5pt + primary)
    ]
  }
  body
  pagebreak(weak: true)
}

#let card(body, accent: none, w: 100%) = box(
  width: w,
  fill: if accent == none { pale-blue } else { white },
  stroke: if accent == none { none } else { 1.5pt + accent },
  inset: (x: 12pt, y: 10pt),
  radius: 6pt,
  body,
)
#let card-title(body, color: dark-blue) = text(size: 15pt, weight: "bold", fill: color, body)

#let node(title, api: none, detail, w: 2.55in, emphasized: false) = box(
  width: w,
  fill: if emphasized { white } else { pale-blue },
  stroke: if emphasized { 1.5pt + primary } else { none },
  inset: (x: 10pt, y: 10pt),
  radius: 6pt,
  align(center)[
    #text(size: 15pt, weight: "bold", fill: dark-blue)[#title]
    #if api != none { linebreak(); text(size: 11pt)[#raw(api)] }
    \ #text(size: 11pt, fill: sub-gray)[#detail]
  ],
)
#let arrow(label: none, symbol: "→") = box(align(center)[
  #if label != none { text(size: 9pt, fill: sub-gray)[#label]; linebreak() }
  #text(size: 20pt, fill: primary)[#symbol]
])

// ダークブルーの帯（白テキストはこの上のみ）
#let band(body) = block(
  width: 100%, fill: dark-blue, inset: (x: 14pt, y: 10pt), radius: 6pt,
  align(center, text(fill: white, size: 15pt, weight: "bold", body)),
)

#let logo() = if logo-path != none {
  // 横長ロゴ w:1.5in（アスペクト比 2.85:1 を保持）。周囲は 30% 以上空ける
  pad(x: 0.45in, y: 0.3in, image(logo-path, width: 1.5in))
}

#let apple-intro = "https://developer.apple.com/documentation/devicecheck/establishing-your-app-s-integrity"
#let apple-validate = "https://developer.apple.com/documentation/devicecheck/validating-apps-that-connect-to-your-server"
#let apple-service = "https://developer.apple.com/documentation/devicecheck/dcappattestservice"
#let apple-guide-ja = "https://developer.apple.com/jp/documentation/devicecheck/attestation-object-validation-guide"
#let lib-node = "https://github.com/uebelack/node-app-attest"
#let lib-rust = "https://crates.io/crates/appattest"
#let lib-swift = "https://github.com/iansampson/AppAttest"

// =====================================================================
// 1. 表紙
#slide[
  #v(1fr)
  #align(center)[
    #text(size: 12pt, fill: primary, weight: "bold")[DeviceCheck / App Attest]
    #v(0.3em)
    #text(size: 28pt, weight: "bold", fill: dark-blue)[App Attest で「本物のアプリ」だけを通す]
    #v(0.5em)
    #text(size: 15pt, fill: sub-gray)[改竄アプリ・非正規クライアントからのリクエストを拒否する]
    #logo()
  ]
  #v(1fr)
]

// 2. 知ってますか？
#slide[
  #v(1fr)
  #align(center)[
    #text(size: 28pt, weight: "bold", fill: dark-blue)[App Attest、知ってますか？]
    #v(0.6em)
    #text(size: 15pt, fill: sub-gray)[Apple が iOS 14 から提供している、アプリの真正性検証の仕組み]
  ]
  #v(1fr)
]

// 3. 攻撃の種類
#slide(title: "攻撃の種類（例: ゲームサーバ）")[
  #grid(
    columns: (1fr, 1fr),
    gutter: 18pt,
    card(accent: red)[
      #card-title(color: red)[① 改竄したアプリ]
      - アプリバイナリを書き換えて再署名
      - スコア・所持アイテムを改竄して送信
      - チェックをスキップする処理を注入
    ],
    card(accent: red)[
      #card-title(color: red)[② 正規アプリ以外から]
      - API を解析して CLI ツール / スクリプトから直接叩く
      - ボットで大量にリクエスト
      - そもそも *アプリバイナリを持っていない*
    ],
  )
  #v(1fr)
  #band[どちらも「リクエストの中身」だけ見ても正規アプリと見分けにくい]
  #v(1fr)
]

// 4. App Attest とは
#slide(title: "App Attest とは", refs: (apple-intro, apple-service))[
  #card[
    #align(center, text(size: 16pt)[
      サーバが受け取ったリクエストが\
      *正規のアプリインスタンス* から来たものかを検証する
    ])
  ]
  #v(0.6em)
  - DeviceCheck フレームワークの `DCAppAttestService` が提供
  - 鍵ペアを *Secure Enclave* 内で生成
    - 秘密鍵はどのプロセスからも直接読み出し・変更できない
  - Apple がその鍵を「正規アプリのもの」と証明（Attestation）
  - 以後のリクエストはその鍵で署名（Assertion）
  - 検証はアプリではなく *サーバ* が行う（アプリ自身の判定は改竄され得る）
]

// 5. 流れ
#slide(title: "流れ: GenKey → Attestation → Assertion", refs: (apple-intro,))[
  #align(center, grid(
    columns: 5,
    align: horizon,
    column-gutter: 8pt,
    node("GenKey", api: "generateKey", [Secure Enclave で鍵生成\ → keyId を保存]),
    arrow(),
    node("Attestation", api: "attestKey", [Apple が鍵を証明\ → サーバが検証・公開鍵を保存]),
    arrow(),
    node("Assertion", api: "generateAssertion", [リクエストに署名\ → サーバが公開鍵で検証]),
  ))
  #v(0.8em)
  - Attestation は鍵ごとに *最初の1回*（重い）
  - Assertion は重要なリクエストのたびに（軽い）
  - どちらもサーバ発行の *一回限りのランダムな challenge*（16 byte 以上）を含め、リプレイ攻撃を防ぐ
]

// 6. どう防ぐか
#slide(title: "紹介した攻撃をどう防ぐか", refs: (apple-intro, apple-validate))[
  #grid(
    columns: (1fr, 1fr),
    gutter: 18pt,
    card(accent: green)[
      #card-title(color: green)[① 改竄したアプリ]
      - Attestation に App ID（Team ID + Bundle ID）のハッシュが入る
      - 正規アプリとして証明されない鍵は登録できない
      - → 改竄アプリからの登録・リクエストを拒否
    ],
    card(accent: green)[
      #card-title(color: green)[② CLI ツール等]
      - Secure Enclave の秘密鍵がないので Assertion の署名を作れない
      - challenge は一回限り → 正規の通信を録って再送してもダメ
      - → 署名のないリクエストを拒否
    ],
  )
  #v(0.6em)
  #text(size: 11pt, fill: sub-gray)[
    ※ 非対応デバイスもあるので `isSupported` を確認。Apple はリスク判定の材料として Fraud metric（receipt）も提供
  ]
]

// 7. 実装: クライアント
#slide(title: "実装: クライアント", refs: (apple-intro, apple-service))[
  #grid(
    columns: (1.35fr, 1fr),
    gutter: 18pt,
    block(fill: pale-blue, inset: 10pt, radius: 6pt, width: 100%)[
      #set text(size: 9.5pt)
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
      #text(size: 15pt, weight: "bold", fill: primary)[主役は2つの API]
      - `attestKey`
      - `generateAssertion`
      #v(0.3em)
      #text(size: 15pt, weight: "bold", fill: primary)[ほかに必要なもの]
      - サーバから challenge を取得
      - SHA256 でハッシュ（CryptoKit）
      - keyId の永続化（再取得手段がない）
      #v(0.3em)
      #text(weight: "bold", fill: dark-blue)[→ クライアントはシンプル]
    ],
  )
]

// 8. 実装: サーバ
#slide(title: "実装: サーバ ── 大変", refs: (apple-validate, apple-guide-ja, lib-node, lib-rust, lib-swift))[
  #set text(size: 13pt)
  #grid(
    columns: (1.15fr, 1fr),
    gutter: 20pt,
    [
      Apple は検証用 API を *提供していない* → 自前で検証\
      Attestation の検証だけでもこれだけある:
      + x5c の証明書チェーンを App Attest Root CA で検証
      + nonce = SHA256(authData ‖ SHA256(challenge)) を照合
      + 公開鍵の SHA256 と keyId を照合
      + RP ID と SHA256(App ID) を照合
      + counter = 0、aaguid（develop / 本番）を確認
      + credentialId と keyId を照合 …
    ],
    [
      #text(size: 15pt, weight: "bold", fill: primary)[手順は Apple のガイドにある]\
      #text(size: 11pt, fill: sub-gray)[Attestation Object Validation Guide（日本語版あり）]
      #v(0.2em)
      #text(size: 15pt, weight: "bold", fill: primary)[3rd party 実装もある]
      - JS: `node-app-attest`
      - Rust: `appattest` crate
      - Swift: `AppAttest`
      #v(0.2em)
      #card(accent: orange)[
        #align(center)[
          検証結果 = アプリの真正性そのもの\
          #text(fill: orange, weight: "bold")[ライブラリの中身は要確認]
        ]
      ]
    ],
  )
]

// 9. Demo
#slide(title: "Demo")[
  #align(center, grid(
    columns: 3,
    align: horizon,
    column-gutter: 12pt,
    node("iOS アプリ", [SwiftUI\ DCAppAttestService], w: 2.8in),
    arrow(label: "gRPC", symbol: "⇄"),
    node("検証サーバ", [Rust (tonic)\ appattest crate], w: 2.8in),
  ))
  #v(0.8em)
  + genkey: 鍵を生成
  + Attestation: challenge を取得 → `attestKey` → サーバで検証して公開鍵を保存
  + RPC: `Adder`（足し算）を Assertion 付きで呼ぶ → interceptor で検証してから実行
]

// 10. 今後の展望
#slide(title: "今後の展望")[
  APIキーを管理した *中間サーバ* が、クライアントを Attestation できる構成にしたい
  #v(0.6em)
  #align(center, grid(
    columns: 5,
    align: horizon,
    column-gutter: 6pt,
    node("アプリ", [APIキーを持たない], w: 2.0in),
    arrow(label: "Assertion"),
    node("中間サーバ", [App Attest で検証\ APIキーを保管], w: 2.3in, emphasized: true),
    arrow(label: "APIキー"),
    node("外部 API", [LLM / 有料API など], w: 2.0in),
  ))
  #v(0.6em)
  - アプリに APIキーを埋め込まない
  - 正規アプリからのリクエストだけを外部 API に中継できる
]

// 11. まとめ（最終スライド）
#slide(title: "まとめ", refs: (apple-intro, apple-validate))[
  - App Attest = *正規アプリインスタンス* からのリクエストかをサーバで判定
  - 改竄アプリ・CLI ツールからのリクエストを拒否できる
  - クライアント: `attestKey` / `generateAssertion` でシンプル
  - サーバ: 検証は自前 or 3rd party。*中身を確認して* 使う
  #v(1fr)
  #align(center)[
    #text(size: 26pt, weight: "bold", fill: dark-blue)[ご清聴ありがとうございました]
    #logo()
  ]
  #v(1fr)
]
