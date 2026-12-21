import SwiftUI
import SlideKit

enum Palette {
    static let accent = Color(red: 0.039, green: 0.518, blue: 1.0)
    static let ink = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let sub = Color(red: 0.43, green: 0.43, blue: 0.45)
    static let soft = Color(red: 0.95, green: 0.95, blue: 0.97)
    static let danger = Color(red: 1.0, green: 0.27, blue: 0.23)
    static let ok = Color(red: 0.19, green: 0.82, blue: 0.35)
    static let warn = Color(red: 1.0, green: 0.96, blue: 0.90)
}

/// 参考リンク（スライド左下に表示する）
enum Ref {
    static let establishing = "https://developer.apple.com/documentation/devicecheck/establishing-your-app-s-integrity"
    static let validating = "https://developer.apple.com/documentation/devicecheck/validating-apps-that-connect-to-your-server"
    static let service = "https://developer.apple.com/documentation/devicecheck/dcappattestservice"
    static let guideJa = "https://developer.apple.com/jp/documentation/devicecheck/attestation-object-validation-guide"
    static let libNode = "https://github.com/uebelack/node-app-attest"
    static let libRust = "https://crates.io/crates/appattest"
    static let libSwift = "https://github.com/iansampson/AppAttest"
}

struct AppAttestSlideTheme: SlideTheme {
    let headerSlideStyle = AppHeaderSlideStyle()
    let itemStyle = AppItemStyle()
    let indexStyle = AppIndexStyle()
}

struct AppHeaderSlideStyle: HeaderSlideStyle {
    nonisolated init() {}

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 56) {
            VStack(alignment: .leading, spacing: 16) {
                configuration.header
                    .font(.system(size: 76, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Capsule()
                    .fill(Palette.accent)
                    .frame(width: 180, height: 10)
            }
            VStack(alignment: .leading, spacing: 32) {
                configuration.content
                    .font(.system(size: 42))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 100)
        .padding(.top, 70)
        .padding(.bottom, 150)
    }
}

struct AppItemStyle: ItemStyle {
    nonisolated init() {}

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline, spacing: 18) {
                switch configuration.accessory {
                case .bullet:
                    Text(configuration.itemDepth == 0 ? "•" : "–")
                        .foregroundStyle(configuration.itemDepth == 0 ? Palette.accent : Palette.sub)
                case .string(let text):
                    Text(text).fontWeight(.semibold)
                case .number(let number):
                    Text("\(number).").fontWeight(.semibold).foregroundStyle(Palette.accent)
                case nil:
                    EmptyView()
                }
                configuration.label
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let child = configuration.child {
                child
                    .font(.system(size: 34))
                    .padding(.leading, 48)
            }
        }
    }
}

struct AppIndexStyle: IndexStyle {
    nonisolated init() {}

    func makeBody(configuration: Configuration) -> some View {
        Text("\(configuration.slideIndexController.currentIndex + 1) / \(configuration.slideIndexController.slides.count)")
            .font(.system(size: 26))
            .foregroundStyle(Palette.sub)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(36)
    }
}
