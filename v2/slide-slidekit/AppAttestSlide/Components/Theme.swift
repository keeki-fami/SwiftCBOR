import AppKit
import SwiftUI
import SlideKit

/// slide.md「skill(v2)」のカラーパレット
enum Palette {
    static let primary = Color(hex: 0x2C92D5)
    static let darkBlue = Color(hex: 0x1B5E8A)
    static let lightBlue = Color(hex: 0x7FB8DB)
    static let paleBlue = Color(hex: 0xEAF3FB)
    static let orange = Color(hex: 0xE8913A)
    static let green = Color(hex: 0x5AAE61)
    static let red = Color(hex: 0xD45B5B)
    static let body = Color(hex: 0x333333)
    static let sub = Color(hex: 0x666666)
    static let note = Color(hex: 0x999999)
    /// 外周の装飾枠（グレー〜ブルーのグラデーション）
    static let frame = LinearGradient(
        colors: [Color(hex: 0xD5DCE3), lightBlue],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// スタイルガイドは 10in × 5.625in 基準の pt 指定。
/// スライドは 1920 × 1080 なので 1in = 192px、1pt = 192 / 72 px。
enum Metrics {
    static let pt: CGFloat = 192.0 / 72.0
    static func inch(_ value: CGFloat) -> CGFloat { value * 192 }

    /// 白いコンテンツエリアの外周の余白
    static let frameInset = inch(0.18)
    /// コンテンツの左右マージン（安全エリア x ≥ 0.5in の内側）
    static let marginX = inch(0.7)
    static let marginTop = inch(0.4)
    /// 参考リンク・ページ番号を置く下端（安全エリア y ≤ 5.3in の内側）
    static let footerBottom = inch(0.38)
}

extension Font {
    /// Noto Sans JP（未インストールならシステムフォントにフォールバック）。サイズは pt で指定する
    static func app(_ pointSize: CGFloat, weight: Font.Weight = .regular) -> Font {
        let size = pointSize * Metrics.pt
        return isNotoSansJPInstalled
            ? .custom("Noto Sans JP", size: size).weight(weight)
            : .system(size: size, weight: weight)
    }

    private static let isNotoSansJPInstalled = NSFontManager.shared.availableFontFamilies.contains("Noto Sans JP")

    static func code(_ pointSize: CGFloat) -> Font {
        .system(size: pointSize * Metrics.pt, design: .monospaced)
    }
}

struct AppAttestSlideTheme: SlideTheme {
    let headerSlideStyle = AppHeaderSlideStyle()
    let itemStyle = AppItemStyle()
    let indexStyle = AppIndexStyle()
}

/// コンテンツスライド: タイトル 20pt ダークブルー + プライマリブルーの下線、本文 14pt
struct AppHeaderSlideStyle: HeaderSlideStyle {
    nonisolated init() {}

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 18 * Metrics.pt) {
            VStack(alignment: .leading, spacing: 6 * Metrics.pt) {
                configuration.header
                    .font(.app(20, weight: .bold))
                    .foregroundStyle(Palette.darkBlue)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Rectangle()
                    .fill(Palette.primary)
                    .frame(width: Metrics.inch(0.9), height: 2.5 * Metrics.pt)
            }
            VStack(alignment: .leading, spacing: 8 * Metrics.pt) {
                configuration.content
                    .font(.app(14))
                    .foregroundStyle(Palette.body)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Metrics.marginX)
        .padding(.top, Metrics.marginTop)
        .padding(.bottom, Metrics.inch(1.0))
    }
}

struct AppItemStyle: ItemStyle {
    nonisolated init() {}

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 5 * Metrics.pt) {
            HStack(alignment: .firstTextBaseline, spacing: 6 * Metrics.pt) {
                switch configuration.accessory {
                case .bullet:
                    Text(configuration.itemDepth == 0 ? "•" : "–")
                        .fontWeight(.bold)
                        .foregroundStyle(configuration.itemDepth == 0 ? Palette.primary : Palette.lightBlue)
                case .string(let text):
                    Text(text).fontWeight(.bold).foregroundStyle(Palette.primary)
                case .number(let number):
                    Text("\(number).").fontWeight(.bold).foregroundStyle(Palette.primary)
                case nil:
                    EmptyView()
                }
                configuration.label
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let child = configuration.child {
                child
                    .font(.app(13))
                    .padding(.leading, 14 * Metrics.pt)
            }
        }
    }
}

struct AppIndexStyle: IndexStyle {
    nonisolated init() {}

    func makeBody(configuration: Configuration) -> some View {
        Text("\(configuration.slideIndexController.currentIndex + 1) / \(configuration.slideIndexController.slides.count)")
            .font(.app(9))
            .foregroundStyle(Palette.note)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(.trailing, Metrics.inch(0.6))
            .padding(.bottom, Metrics.footerBottom)
    }
}

/// 背景: 外周のグラデーション枠 + 中央の白い角丸コンテンツエリア
struct SlideBackground: View {
    var body: some View {
        ZStack {
            Palette.frame
            RoundedRectangle(cornerRadius: 10 * Metrics.pt)
                .fill(.white)
                .padding(Metrics.frameInset)
        }
    }
}
