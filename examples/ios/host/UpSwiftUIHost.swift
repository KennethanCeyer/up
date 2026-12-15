import SwiftUI

/// Native SwiftUI renderer for the isomorphic `up_ui.up` declarative widget tree.
/// Mirrors `UpActivity.java` on Android so a single `.up` app renders natively on both iOS and Android.
public struct UpSwiftUIHost: View {
    @StateObject private var store = UpAppStore()
    @State private var inputBuffers: [String: String] = [:]

    public init() {}

    public var body: some View {
        Group {
            if let root = store.root {
                renderScaffold(root)
            } else {
                ProgressView("Loading up native engine...")
            }
        }
    }

    private func isDark(_ root: UpWidgetNode) -> Bool {
        root.propBool("dark")
    }

    @ViewBuilder
    private func renderScaffold(_ node: UpWidgetNode) -> some View {
        let dark = isDark(node)
        let bg = dark ? Color.black : Color.white
        let fg = dark ? Color.white : Color(red: 0.06, green: 0.07, blue: 0.09)
        let border = dark ? Color(white: 0.16) : Color(white: 0.90)

        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                // Top navigation bar
                HStack {
                    if !node.prop("drawerToggleAction").isEmpty {
                        Button(action: { store.dispatch(node.prop("drawerToggleAction")) }) {
                            Image(systemName: "line.3.horizontal")
                                .foregroundColor(fg)
                                .padding(.trailing, 6)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(node.text ?? "up App")
                            .font(.headline.weight(.bold))
                            .foregroundColor(fg)
                        if !node.prop("subtitle").isEmpty {
                            Text(node.prop("subtitle"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                    if !node.prop("appBarActionLabel").isEmpty {
                        Button(node.prop("appBarActionLabel")) {
                            store.dispatch(node.prop("appBarActionId"))
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(fg)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(bg)
                .overlay(Rectangle().frame(height: 1).foregroundColor(border), alignment: .bottom)

                // Body content
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { _, child in
                        renderNode(child, dark: dark)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(bg)

                // Optional bottom navigation bar
                if !node.prop("bottomNavItems").isEmpty {
                    let items = node.prop("bottomNavItems").split(separator: "|").map(String.init)
                    let active = node.prop("bottomNavActive")
                    let navAct = node.prop("bottomNavAction")
                    HStack {
                        ForEach(items, id: \.self) { item in
                            Button(action: { store.dispatch(navAct, payload: item) }) {
                                Text(item)
                                    .font(.caption.weight(item == active ? .bold : .regular))
                                    .foregroundColor(item == active ? fg : .secondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                            }
                        }
                    }
                    .background(bg)
                    .overlay(Rectangle().frame(height: 1).foregroundColor(border), alignment: .top)
                }
            }

            // Optional floating action button
            if !node.prop("fabLabel").isEmpty {
                Button(action: { store.dispatch(node.prop("fabAction")) }) {
                    Text(node.prop("fabLabel"))
                        .font(.title2.weight(.bold))
                        .foregroundColor(dark ? .black : .white)
                        .frame(width: 52, height: 52)
                        .background(fg)
                        .clipShape(Circle())
                }
                .padding(20)
            }
        }
        .preferredColorScheme(dark ? .dark : .light)
    }

    private func renderNode(_ node: UpWidgetNode, dark: Bool) -> AnyView {
        let fg = dark ? Color.white : Color(red: 0.06, green: 0.07, blue: 0.09)
        let surface = dark ? Color(white: 0.08) : Color(white: 0.97)
        let border = dark ? Color(white: 0.18) : Color(white: 0.89)
        let pad = CGFloat(node.propInt("padding"))
        let gap = CGFloat(node.propInt("gap", default: 8))

        switch node.kind {
        case "column":
            return AnyView(
                VStack(alignment: .leading, spacing: gap) {
                    ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { _, c in
                        renderNode(c, dark: dark)
                    }
                }
                .padding(pad)
                .frame(maxWidth: .infinity, alignment: .leading)
            )
        case "row":
            return AnyView(
                HStack(spacing: gap) {
                    ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { _, c in
                        renderNode(c, dark: dark)
                    }
                }
                .padding(pad)
            )
        case "center":
            return AnyView(
                VStack {
                    Spacer()
                    ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { _, c in
                        renderNode(c, dark: dark)
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            )
        case "scroll":
            return AnyView(
                ScrollView {
                    VStack(alignment: .leading, spacing: gap) {
                        ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { _, c in
                            renderNode(c, dark: dark)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            )
        case "grid":
            let cols = max(1, node.propInt("columns", default: 2))
            let gridItems = Array(repeating: GridItem(.flexible(), spacing: gap), count: cols)
            return AnyView(
                LazyVGrid(columns: gridItems, spacing: gap) {
                    ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { _, c in
                        renderNode(c, dark: dark)
                    }
                }
                .padding(pad)
            )
        case "stack":
            return AnyView(
                ZStack(alignment: .topLeading) {
                    ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { _, c in
                        renderNode(c, dark: dark)
                    }
                }
                .padding(pad)
            )
        case "card":
            let radius = CGFloat(node.propInt("radius", default: 10))
            return AnyView(
                VStack(alignment: .leading, spacing: gap) {
                    ForEach(Array((node.children ?? []).enumerated()), id: \.offset) { _, c in
                        renderNode(c, dark: dark)
                    }
                }
                .padding(pad > 0 ? pad : 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(surface)
                .overlay(RoundedRectangle(cornerRadius: radius).stroke(border, lineWidth: 1))
                .cornerRadius(radius)
            )
        case "text":
            let sz = CGFloat(node.propInt("size", default: 15))
            let weight: Font.Weight = node.propBool("bold") ? .bold : .regular
            let font: Font = node.propBool("mono") ? .system(size: sz, weight: weight, design: .monospaced) : .system(size: sz, weight: weight)
            let txtColor: Color = node.prop("color") == "secondary" ? .secondary : fg
            return AnyView(
                Text(node.text ?? "")
                    .font(font)
                    .foregroundColor(txtColor)
                    .strikethrough(node.propBool("strike"))
            )
        case "badge":
            return AnyView(
                Text(node.text ?? "")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(fg)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(surface)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(border, lineWidth: 1))
                    .cornerRadius(4)
            )
        case "button":
            let isOutline = node.prop("variant") == "outline"
            return AnyView(
                Button(action: { store.dispatch(node.prop("onClick")) }) {
                    Text(node.text ?? "")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(isOutline ? fg : (dark ? .black : .white))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(isOutline ? Color.clear : fg)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(fg, lineWidth: 1))
                        .cornerRadius(6)
                }
                .disabled(node.propBool("disabled"))
            )
        case "chip":
            let sel = node.propBool("selected")
            return AnyView(
                Button(action: { store.dispatch(node.prop("onClick")) }) {
                    Text(node.text ?? "")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(sel ? (dark ? .black : .white) : fg)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(sel ? fg : surface)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(border, lineWidth: 1))
                        .cornerRadius(14)
                }
            )
        case "checkbox":
            let checked = node.propBool("checked")
            return AnyView(
                Button(action: { store.dispatch(node.prop("onToggle")) }) {
                    HStack(spacing: 8) {
                        Image(systemName: checked ? "checkmark.square.fill" : "square")
                            .foregroundColor(fg)
                        Text(node.text ?? "")
                            .foregroundColor(fg)
                            .strikethrough(checked)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            )
        case "switch":
            let checked = node.propBool("checked")
            return AnyView(
                Toggle(isOn: Binding(
                    get: { checked },
                    set: { _ in store.dispatch(node.prop("onToggle")) }
                )) {
                    Text(node.text ?? "").foregroundColor(fg)
                }
                .tint(fg)
            )
        case "progress":
            let val = Double(node.propInt("value"))
            let maxV = max(1.0, Double(node.propInt("max", default: 100)))
            return AnyView(ProgressView(value: val, total: maxV).tint(fg))
        case "input":
            let key = node.id ?? "input"
            let binding = Binding<String>(
                get: { inputBuffers[key] ?? (node.text ?? "") },
                set: { newVal in
                    inputBuffers[key] = newVal
                    if !node.prop("onChange").isEmpty {
                        store.dispatch(node.prop("onChange"), payload: newVal)
                    }
                }
            )
            return AnyView(
                TextField(node.prop("placeholder"), text: binding)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        if !node.prop("onSubmit").isEmpty {
                            store.dispatch(node.prop("onSubmit"), payload: binding.wrappedValue)
                        }
                    }
            )
        case "divider":
            return AnyView(Divider())
        case "spacer":
            return AnyView(Spacer().frame(height: CGFloat(node.propInt("size", default: 8))))
        default:
            return AnyView(EmptyView())
        }
    }
}
