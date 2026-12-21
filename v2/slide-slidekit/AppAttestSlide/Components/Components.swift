import SwiftUI

/// 参考リンク（スライド左下）
enum Ref {
    static let establishing = "https://developer.apple.com/documentation/devicecheck/establishing-your-app-s-integrity"
    static let validating = "https://developer.apple.com/documentation/devicecheck/validating-apps-that-connect-to-your-server"
    static let service = "https://developer.apple.com/documentation/devicecheck/dcappattestservice"
    static let guideJa = "https://developer.apple.com/jp/documentation/devicecheck/attestation-object-validation-guide"
    static let libNode = "https://github.com/uebelack/node-app-attest"
    static let libRust = "https://crates.io/crates/appattest"
    static let libSwift = "https://github.com/iansampson/AppAttest"
}

struct References: View {
    let urls: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 2 * Metrics.pt) {
            Text("参考:")
            ForEach(urls, id: \.self) { url in
                // Link ビューは PDF 書き出し時に描画されないため、リンク付き Text を使う
                Text(.init("[\(url)](\(url))"))
            }
        }
        .font(.app(9))
        .foregroundStyle(Palette.note)
        .tint(Palette.note)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .padding(.leading, Metrics.marginX)
        .padding(.bottom, Metrics.footerBottom)
    }
}

extension View {
    /// 参考リンクをスライドの左下に重ねる
    func references(_ urls: String...) -> some View {
        overlay { References(urls: urls) }
    }
}

/// カード。accent なし: 薄いブルー背景 / accent あり: 白背景 + 色枠
struct Card<Content: View>: View {
    var accent: Color? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, 12 * Metrics.pt)
            .padding(.vertical, 10 * Metrics.pt)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(accent == nil ? Palette.paleBlue : .white, in: RoundedRectangle(cornerRadius: 6 * Metrics.pt))
            .overlay {
                if let accent {
                    RoundedRectangle(cornerRadius: 6 * Metrics.pt).strokeBorder(accent, lineWidth: 1.5 * Metrics.pt)
                }
            }
    }
}

/// カード見出し（15pt）
struct CardTitle: View {
    let text: String
    var color: Color = Palette.darkBlue

    init(_ text: String, color: Color = Palette.darkBlue) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text).font(.app(15, weight: .bold)).foregroundStyle(color)
    }
}

/// セクション見出し（15pt プライマリブルー）
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.app(15, weight: .bold)).foregroundStyle(Palette.primary)
    }
}

/// ダークブルーの帯。白テキストはこの上でのみ使う
struct Band: View {
    let text: LocalizedStringKey
    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text)
            .font(.app(15, weight: .bold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10 * Metrics.pt)
            .background(Palette.darkBlue, in: RoundedRectangle(cornerRadius: 6 * Metrics.pt))
    }
}

/// 図のノード
struct Node: View {
    let title: String
    var api: String? = nil
    let detail: String
    var width: CGFloat = Metrics.inch(2.55)
    var emphasized = false

    var body: some View {
        VStack(spacing: 3 * Metrics.pt) {
            Text(title)
                .font(.app(15, weight: .bold))
                .foregroundStyle(Palette.darkBlue)
            if let api {
                Text(api).font(.code(11)).foregroundStyle(Palette.darkBlue)
            }
            Text(detail)
                .font(.app(11))
                .foregroundStyle(Palette.sub)
                .multilineTextAlignment(.center)
        }
        .padding(10 * Metrics.pt)
        .frame(width: width)
        .frame(minHeight: Metrics.inch(1.05))
        .background(emphasized ? Color.white : Palette.paleBlue, in: RoundedRectangle(cornerRadius: 6 * Metrics.pt))
        .overlay {
            if emphasized {
                RoundedRectangle(cornerRadius: 6 * Metrics.pt).strokeBorder(Palette.primary, lineWidth: 1.5 * Metrics.pt)
            }
        }
    }
}

struct Arrow: View {
    var label: String? = nil
    var symbol = "arrow.right"

    var body: some View {
        VStack(spacing: 2 * Metrics.pt) {
            if let label {
                Text(label).font(.app(9)).foregroundStyle(Palette.sub)
            }
            Image(systemName: symbol)
                .font(.system(size: 18 * Metrics.pt))
                .foregroundStyle(Palette.primary)
        }
        .fixedSize()
    }
}

/// インラインのコード表記
func mono(_ text: String) -> Text {
    Text(text).monospaced().foregroundColor(Palette.darkBlue)
}

/// ロゴ。画像アセット "Logo"（横長 2.85:1）を Assets.xcassets に追加すると表示される。
/// 表紙と最終スライドのみで使い、周囲に 30% 以上の余白（左右 0.45in / 上下 0.3in）を取る。
struct LogoIfAvailable: View {
    var body: some View {
        if NSImage(named: "Logo") != nil {
            Image("Logo")
                .resizable()
                .aspectRatio(2.85, contentMode: .fit)
                .frame(width: Metrics.inch(1.5))
                .padding(.horizontal, Metrics.inch(0.45))
                .padding(.vertical, Metrics.inch(0.3))
        }
    }
}
