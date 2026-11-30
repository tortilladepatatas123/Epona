// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos

/// Operaciones sobre elementos. Quedan fuera del actor principal porque
/// PhotoKit ejecuta sus bloques en segundo plano.
enum AssetActions {
    static func toggleFavorite(_ asset: PHAsset) async throws {
        let newValue = !asset.isFavorite
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest(for: asset).isFavorite = newValue
        }
    }

    /// El sistema pide confirmación al usuario antes de borrar.
    static func delete(_ asset: PHAsset) async throws {
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.deleteAssets([asset] as NSArray)
            }
        } catch let error as PHPhotosError where error.code == .userCancelled {
            // Cancelar no es un fallo.
        }
    }

    /// Copia el archivo (la versión editada si la hay) a una carpeta temporal.
    static func exportForSharing(_ asset: PHAsset) async throws -> URL {
        let preferred: [PHAssetResourceType] = asset.mediaType == .video
            ? [.fullSizeVideo, .video]
            : [.fullSizePhoto, .photo]
        let resources = PHAssetResource.assetResources(for: asset)
        let match = preferred.lazy
            .compactMap { type in resources.first { $0.type == type } }
            .first
        guard let resource = match ?? resources.first else {
            throw CocoaError(.fileNoSuchFile)
        }

        let fileManager = FileManager.default
        let directory = fileManager.temporaryDirectory
            .appendingPathComponent("share", isDirectory: true)
        // Elimina lo exportado la vez anterior.
        try? fileManager.removeItem(at: directory)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent(resource.originalFilename)

        let options = PHAssetResourceRequestOptions()
        options.isNetworkAccessAllowed = true

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHAssetResourceManager.default().writeData(
                for: resource, toFile: url, options: options
            ) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
        return url
    }
}
