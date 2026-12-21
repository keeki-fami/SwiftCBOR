import SwiftUI

/// スライド左下に参考リンクを表示する
struct References: View {
    let urls: [String]

    init(_ urls: String...) {
        self.urls = urls
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("参考:")
            ForEach(urls, id: \.self) { url in
                // Link ビューは PDF 書き出し時に描画されないため、リンク付き Text を使う
                Text(.init("[\(url)](\(url))"))
            }
        }
        .font(.system(size: 18))
        .foregroundStyle(Palette.sub)
        .tint(Palette.sub)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .padding(.leading, 100)
        .padding(.bottom, 32)
    }
}

extension View {
    /// 参考リンクをスライドの左下に重ねる
    func references(_ urls: String...) -> some View {
        overlay {
            References(urls: urls)
        }
    }
}

extension References {
    init(urls: [String]) {
        self.urls = urls
    }
}

/// 角丸のボックス
struct Card<Content: View>: View {
    var fill: Color = Palette.soft
    var stroke: Color? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, 36)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: 24))
            .overlay {
                if let stroke {
                    RoundedRectangle(cornerRadius: 24).strokeBorder(stroke, lineWidth: 5)
                }
            }
    }
}

/// 図のノード
struct Node: View {
    let title: String
    var api: String? = nil
    let detail: String
    var highlighted = false

    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.system(size: 42, weight: .bold))
            if let api {
                Text(api)
                    .font(.system(size: 28, design: .monospaced))
            }
            Text(detail)
                .font(.system(size: 28))
                .foregroundStyle(Palette.sub)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 28)
        .frame(maxWidth: .infinity, minHeight: 230)
        .background(highlighted ? Color.white : Palette.soft, in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            if highlighted {
                RoundedRectangle(cornerRadius: 24).strokeBorder(Palette.accent, lineWidth: 5)
            }
        }
    }
}

struct Arrow: View {
    var label: String? = nil
    var symbol = "arrow.right"

    var body: some View {
        VStack(spacing: 6) {
            if let label {
                Text(label)
                    .font(.system(size: 22))
                    .foregroundStyle(Palette.sub)
            }
            Image(systemName: symbol)
                .font(.system(size: 52, weight: .semibold))
                .foregroundStyle(Palette.accent)
        }
        .fixedSize()
    }
}

/// インラインのコード表記
func mono(_ text: String) -> Text {
    Text(text).monospaced()
}
