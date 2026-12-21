import SwiftUI
import PhotosUI
import UIKit

@main
struct FigurinhasApp: App {
    var body: some Scene {
        WindowGroup { StickerMakerView() }
    }
}

struct StickerMakerView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var image: UIImage?
    @State private var exportedURL: URL?
    @State private var zoom: Double = 1
    @State private var status = "Escolha uma foto para começar."

    private let canvasSize = CGSize(width: 512, height: 512)

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("SEU ESTÚDIO").font(.caption.weight(.bold)).tracking(2).foregroundStyle(.green)
                    Text("Crie suas figurinhas.").font(.largeTitle.bold())
                    Text("Tudo é processado no próprio iPhone.")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                ZStack {
                    RoundedRectangle(cornerRadius: 28).fill(Color(uiColor: .secondarySystemBackground))
                    if let image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .scaleEffect(zoom)
                            .frame(width: 280, height: 280)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "face.smiling").font(.system(size: 48))
                            Text("Sua figurinha aparecerá aqui").foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(width: 280, height: 280)

                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("Escolher imagem", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity).padding()
                        .background(Color.green, in: RoundedRectangle(cornerRadius: 16))
                        .foregroundStyle(.white).fontWeight(.semibold)
                }
                .onChange(of: selectedItem) { _, item in
                    Task {
                        guard let data = try? await item?.loadTransferable(type: Data.self),
                              let loaded = UIImage(data: data) else {
                            status = "Não foi possível abrir essa imagem."
                            return
                        }
                        image = loaded
                        status = "Imagem carregada."
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Zoom")
                        Spacer()
                        Text("\(Int(zoom * 100))%").monospacedDigit()
                    }
                    Slider(value: $zoom, in: 1...2.5)
                        .tint(.green)
                }

                Button {
                    exportSticker()
                } label: {
                    Label("Preparar figurinha", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity).padding()
                        .background(image == nil ? Color.gray : Color(uiColor: .label),
                                    in: RoundedRectangle(cornerRadius: 16))
                        .foregroundStyle(Color(uiColor: .systemBackground))
                        .fontWeight(.semibold)
                }
                .disabled(image == nil)

                if let exportedURL {
                    ShareLink(item: exportedURL) {
                        Label("Compartilhar imagem", systemImage: "paperplane")
                    }
                    .tint(.green)
                }

                Text(status).font(.footnote).foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            .padding(24)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("FIGURINHAS").font(.caption.weight(.bold)).tracking(2)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func exportSticker() {
        guard let image else { return }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: canvasSize, format: format)
        let result = renderer.image { context in
            UIColor.clear.setFill()
            context.fill(CGRect(origin: .zero, size: canvasSize))
            let source = image.size
            let base = max(canvasSize.width / source.width, canvasSize.height / source.height) * zoom
            let size = CGSize(width: source.width * base, height: source.height * base)
            let rect = CGRect(x: (canvasSize.width - size.width) / 2,
                              y: (canvasSize.height - size.height) / 2,
                              width: size.width, height: size.height)
            image.draw(in: rect)
        }
        guard let data = result.pngData() else {
            status = "Falha ao preparar a imagem."
            return
        }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("figurinha-\(UUID().uuidString).png")
        do {
            try data.write(to: url)
            exportedURL = url
            status = "Imagem 512 × 512 preparada. A integração de pacote WhatsApp será adicionada na próxima etapa."
        } catch {
            status = "Não foi possível salvar a imagem."
        }
    }
}
