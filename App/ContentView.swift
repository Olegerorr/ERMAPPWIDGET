import SwiftUI
import PhotosUI
import WidgetKit

struct ContentView: View {
    @State private var config = WidgetConfigStore.load()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var shareCode = ""
    @State private var importCode = ""
    @State private var alertMessage = ""
    @State private var showingAlert = false
    @State private var weatherLine = "Tap Refresh to load weather"
    @State private var isRefreshingWeather = false

    private let accentOptions = ["#B7A2FF", "#65D6C5", "#FF9A76", "#7DB5FF", "#FF7AB6", "#FFFFFF"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    WidgetPreview(config: config, weatherLine: weatherLine)
                        .frame(maxWidth: .infinity)
                    editorSection
                    appearanceSection
                    backgroundSection
                    contentSection
                    sharingSection
                    Button {
                        saveConfig()
                    } label: {
                        Label("Save Widget", systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(config.accentColor)
                    .foregroundStyle(.black)
                }
                .padding()
            }
            .background(Color(red: 0.055, green: 0.05, blue: 0.09))
            .navigationTitle("Erm Ztudio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        config = .default
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .accessibilityLabel("Reset design")
                }
            }
            .alert("Erm Ztudio", isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .task(id: selectedPhoto) {
                await importSelectedPhoto()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("WIDGET DESIGNER")
                .font(.caption.weight(.bold))
                .tracking(2.5)
                .foregroundStyle(config.accentColor)
            Text("Build your own\nhome screen.")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .lineSpacing(-2)
            Text("Design it. Save it. Share it.")
                .foregroundStyle(.white.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var editorSection: some View {
        sectionCard("Content", icon: "slider.horizontal.3") {
            labeledField("Widget title") {
                TextField("Title", text: $config.title)
                    .textFieldStyle(.roundedBorder)
            }
            labeledField("Subtitle / custom text") {
                TextField("Text shown in widget", text: $config.subtitle, axis: .vertical)
                    .lineLimit(1...3)
                    .textFieldStyle(.roundedBorder)
            }
            labeledField("Widget type") {
                Picker("Widget type", selection: $config.contentType) {
                    ForEach(WidgetContentType.allCases) { type in
                        Label(type.rawValue, systemImage: type.symbol).tag(type)
                    }
                }
                .pickerStyle(.menu)
                .tint(config.accentColor)
            }
            labeledField("Size") {
                Picker("Size", selection: $config.size) {
                    ForEach(WidgetSizeChoice.allCases) { size in
                        Text(size.rawValue).tag(size)
                    }
                }
                .pickerStyle(.segmented)
            }
            if config.contentType == .weather {
                labeledField("City for weather") {
                    HStack {
                        TextField("City", text: $config.city)
                            .textFieldStyle(.roundedBorder)
                        Button {
                            Task { await refreshWeather() }
                        } label: {
                            if isRefreshingWeather {
                                ProgressView()
                            } else {
                                Image(systemName: "arrow.clockwise")
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    Text(weatherLine)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            Toggle("Show title", isOn: $config.showTitle)
            Toggle("Show subtitle", isOn: $config.showSubtitle)
                .tint(config.accentColor)
        }
    }

    private var appearanceSection: some View {
        sectionCard("Appearance", icon: "paintpalette") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Accent color")
                    .font(.subheadline.weight(.medium))
                HStack(spacing: 12) {
                    ForEach(accentOptions, id: \.self) { hex in
                        Button {
                            config.accentHex = hex
                        } label: {
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 34, height: 34)
                                .overlay {
                                    if config.accentHex == hex {
                                        Image(systemName: "checkmark")
                                            .font(.caption.bold())
                                            .foregroundStyle(.black)
                                    }
                                }
                                .overlay(Circle().stroke(.white.opacity(config.accentHex == hex ? 1 : 0.15), lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Font size")
                    Spacer()
                    Text("\(Int(config.fontSize)) pt")
                        .foregroundStyle(.secondary)
                }
                Slider(value: $config.fontSize, in: 14...36, step: 1)
                    .tint(config.accentColor)
            }
            labeledField("Background style") {
                Picker("Background", selection: $config.backgroundStyle) {
                    ForEach(WidgetBackgroundStyle.allCases) { style in
                        Text(style.rawValue).tag(style)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var backgroundSection: some View {
        sectionCard("Background", icon: "photo") {
            if config.backgroundStyle == .photo {
                PhotosPicker(selection: $selectedPhoto, matching: .images, photoLibrary: .shared()) {
                    Label("Choose Photo", systemImage: "photo.on.rectangle.angled")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                Text("The selected image is copied to the shared widget container.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Choose Photo style to use an image from your library.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var contentSection: some View {
        sectionCard("Widget content", icon: "square.grid.2x2") {
            Text(contentDescription)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
            HStack(spacing: 8) {
                Label("Live preview", systemImage: "eye")
                Spacer()
                Label("WidgetKit", systemImage: "square.dashed")
            }
            .font(.caption)
            .foregroundStyle(config.accentColor)
        }
    }

    private var sharingSection: some View {
        sectionCard("Share design", icon: "qrcode") {
            Button {
                do {
                    shareCode = try config.encodedShareCode()
                    UIPasteboard.general.string = shareCode
                    alertMessage = "Share code copied to clipboard. Send it to a friend so they can import the same design."
                    showingAlert = true
                } catch {
                    showError(error)
                }
            } label: {
                Label("Export code & copy", systemImage: "doc.on.doc")
                    .frame(maxWidth: .infinity)
                    .padding(12)
            }
            .buttonStyle(.borderedProminent)
            .tint(config.accentColor)
            .foregroundStyle(.black)

            if !shareCode.isEmpty {
                Text(shareCode)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
            }

            TextField("Paste ERMZ1-… code here", text: $importCode, axis: .vertical)
                .lineLimit(2...5)
                .textFieldStyle(.roundedBorder)

            Button {
                importDesign()
            } label: {
                Label("Import code", systemImage: "square.and.arrow.down")
                    .frame(maxWidth: .infinity)
                    .padding(12)
            }
            .buttonStyle(.bordered)
        }
    }

    private var contentDescription: String {
        switch config.contentType {
        case .clock: return "A large digital clock with the current date."
        case .date: return "A date-focused design with weekday, day, and month."
        case .text: return "Your custom title and text, styled with your chosen colors."
        case .calendar: return "A compact calendar header with the current month and date."
        case .weather: return "Current conditions for \(config.city), fetched from Open-Meteo."
        }
    }

    private func sectionCard<Content: View>(_ title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(config.accentColor)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.08), lineWidth: 1))
    }

    private func labeledField<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.weight(.medium))
            content()
        }
    }

    private func saveConfig() {
        do {
            try WidgetConfigStore.save(config)
            alertMessage = "Your design has been saved. Add or refresh the Erm Ztudio widget from the iOS Home Screen widget gallery."
            showingAlert = true
        } catch { showError(error) }
    }

    private func importDesign() {
        do {
            config = try WidgetConfig.decodeShareCode(importCode)
            try WidgetConfigStore.save(config)
            shareCode = ""
            alertMessage = "Design imported and saved."
            showingAlert = true
        } catch { showError(error) }
    }

    private func importSelectedPhoto() async {
        guard let selectedPhoto,
              let data = try? await selectedPhoto.loadTransferable(type: Data.self),
              let image = UIImage(data: data),
              let jpeg = image.jpegData(compressionQuality: 0.88) else { return }
        do {
            try WidgetConfigStore.savePhoto(jpeg)
            config.backgroundStyle = .photo
            try WidgetConfigStore.save(config)
            alertMessage = "Photo background saved."
            showingAlert = true
        } catch { showError(error) }
    }

    private func refreshWeather() async {
        isRefreshingWeather = true
        defer { isRefreshingWeather = false }
        do {
            let result = try await WeatherClient.fetch(city: config.city)
            weatherLine = "\(result.temperature)° · \(result.description)"
        } catch {
            weatherLine = error.localizedDescription
        }
    }

    private func showError(_ error: Error) {
        alertMessage = error.localizedDescription
        showingAlert = true
    }
}

import UIKit
