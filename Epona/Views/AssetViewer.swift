// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos
import SwiftUI

/// Visor a pantalla completa con paginación horizontal.
struct AssetViewer: View {
    let source: AssetSource
    let initialID: String
    let namespace: Namespace.ID

    @Environment(PhotoLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss

    @State private var assets: PHFetchResult<PHAsset>?
    @State private var currentID: String?
    @State private var currentAsset: PHAsset?
    @State private var sharedFile: SharedFile?
    @State private var isExporting = false
    @State private var isShowingInfo = false
    @State private var errorMessage: String?

    init(source: AssetSource, initialID: String, namespace: Namespace.ID) {
        self.source = source
        self.initialID = initialID
        self.namespace = namespace
        _currentID = State(initialValue: initialID)
    }

    var body: some View {
        Group {
            if let assets {
                pager(assets)
            } else {
                Color.clear
            }
        }
        .background(Color(.systemBackground))
        .navigationTitle(currentAsset?.creationDate?.formatted(date: .abbreviated, time: .omitted) ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar { actions }
        .navigationTransition(.zoom(sourceID: currentID ?? initialID, in: namespace))
        .onChange(of: library.revision, initial: true) {
            reload()
        }
        .onChange(of: currentID) { _, id in
            if let id, let asset = asset(withID: id) {
                currentAsset = asset
            }
        }
        .sheet(item: $sharedFile) { file in
            ActivityView(url: file.url)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $isShowingInfo) {
            if let currentAsset {
                AssetInfoView(asset: currentAsset)
                    .presentationDetents([.medium, .large])
            }
        }
        .alert(
            "No se ha podido completar",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )
        ) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func pager(_ assets: PHFetchResult<PHAsset>) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(AssetList(result: assets), id: \.localIdentifier) { asset in
                    page(for: asset)
                        .containerRelativeFrame([.horizontal, .vertical])
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $currentID)
        .scrollIndicators(.hidden)
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func page(for asset: PHAsset) -> some View {
        if asset.mediaType == .video {
            VideoPage(asset: asset, isCurrent: asset.localIdentifier == currentID)
        } else {
            PhotoPage(asset: asset, modificationDate: asset.modificationDate)
        }
    }

    @ToolbarContentBuilder
    private var actions: some ToolbarContent {
        ToolbarItem(placement: .bottomBar) {
            Button("Compartir", systemImage: "square.and.arrow.up") {
                share()
            }
            .disabled(currentAsset == nil || isExporting)
        }
        ToolbarSpacer(.flexible, placement: .bottomBar)
        ToolbarItemGroup(placement: .bottomBar) {
            Button(
                currentAsset?.isFavorite == true ? "Quitar de favoritos" : "Añadir a favoritos",
                systemImage: currentAsset?.isFavorite == true ? "heart.fill" : "heart"
            ) {
                perform { try await AssetActions.toggleFavorite($0) }
            }
            .disabled(currentAsset?.canPerform(.properties) != true)

            Button("Información", systemImage: "info.circle") {
                isShowingInfo = true
            }
            .disabled(currentAsset == nil)
        }
        ToolbarSpacer(.flexible, placement: .bottomBar)
        ToolbarItem(placement: .bottomBar) {
            Button("Eliminar", systemImage: "trash") {
                perform { try await AssetActions.delete($0) }
            }
            .disabled(currentAsset?.canPerform(.delete) != true)
        }
    }

    private func asset(withID id: String) -> PHAsset? {
        PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject
    }

    /// Vuelve a consultar y, si el elemento actual ha desaparecido,
    /// pasa al que ocupa su posición.
    private func reload() {
        let updated = source.fetch()

        if let currentID, let asset = asset(withID: currentID), updated.contains(asset) {
            currentAsset = asset
            assets = updated
        } else if let previous = currentAsset, let old = assets, updated.count > 0 {
            let oldIndex = old.index(of: previous)
            let index = oldIndex == NSNotFound ? 0 : min(oldIndex, updated.count - 1)
            let next = updated.object(at: index)
            assets = updated
            currentAsset = next
            currentID = next.localIdentifier
        } else {
            dismiss()
        }
    }

    private func perform(_ action: @escaping (PHAsset) async throws -> Void) {
        guard let asset = currentAsset else { return }
        Task {
            do {
                try await action(asset)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func share() {
        guard let asset = currentAsset else { return }
        isExporting = true
        Task {
            defer { isExporting = false }
            do {
                let url = try await AssetActions.exportForSharing(asset)
                sharedFile = SharedFile(url: url)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
