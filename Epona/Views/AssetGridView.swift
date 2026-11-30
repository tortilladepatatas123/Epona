// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos
import PhotosUI
import SwiftUI

struct AssetGridView: View {
    let source: AssetSource
    let title: String

    @Environment(PhotoLibrary.self) private var library
    @AppStorage("gridColumns") private var columnCount = 3
    @State private var assets: PHFetchResult<PHAsset>?
    @State private var selection: Selection?
    @Namespace private var transition

    private struct Selection: Hashable {
        let id: String
    }

    init(source: AssetSource, title: String) {
        self.source = source
        self.title = title
    }

    var body: some View {
        content
            .navigationTitle(title)
            .toolbar {
                if library.status == .limited {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Gestionar selección", systemImage: "plus") {
                            presentLimitedPicker()
                        }
                    }
                }
            }
            .navigationDestination(item: $selection) { selected in
                AssetViewer(source: source, initialID: selected.id, namespace: transition)
            }
            .onChange(of: library.revision, initial: true) {
                assets = source.fetch()
            }
    }

    @ViewBuilder
    private var content: some View {
        if let assets {
            if assets.count == 0 {
                ContentUnavailableView("No hay fotos ni vídeos", systemImage: "photo")
            } else {
                grid(assets)
            }
        } else {
            ProgressView()
        }
    }

    private func grid(_ assets: PHFetchResult<PHAsset>) -> some View {
        ScrollView {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: columnCount),
                spacing: 2
            ) {
                ForEach(AssetList(result: assets), id: \.localIdentifier) { asset in
                    Button {
                        selection = Selection(id: asset.localIdentifier)
                    } label: {
                        AssetThumbnail(
                            asset: asset,
                            isFavorite: asset.isFavorite,
                            modificationDate: asset.modificationDate
                        )
                    }
                    .buttonStyle(.plain)
                    .matchedTransitionSource(id: asset.localIdentifier, in: transition)
                    .accessibilityLabel(accessibilityLabel(for: asset))
                }
            }
        }
        // Como en una galería: se abre por lo más reciente, abajo.
        .defaultScrollAnchor(.bottom, for: .initialOffset)
        .simultaneousGesture(
            MagnifyGesture().onEnded { value in
                withAnimation {
                    if value.magnification > 1.15 {
                        columnCount = max(2, columnCount - 1)
                    } else if value.magnification < 0.85 {
                        columnCount = min(7, columnCount + 1)
                    }
                }
            }
        )
    }

    private func accessibilityLabel(for asset: PHAsset) -> String {
        let kind = asset.mediaType == .video ? "Vídeo" : "Foto"
        guard let date = asset.creationDate else { return kind }
        return "\(kind), \(date.formatted(date: .long, time: .shortened))"
    }

    private func presentLimitedPicker() {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        guard var controller = scene?.keyWindow?.rootViewController else { return }
        while let presented = controller.presentedViewController {
            controller = presented
        }
        PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: controller)
    }
}
