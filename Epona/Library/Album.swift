// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos

/// Resumen de un álbum, del usuario o del sistema.
struct Album: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let count: Int
    let cover: PHAsset?

    private init(_ collection: PHAssetCollection, symbol: String) {
        id = collection.localIdentifier
        title = collection.localizedTitle ?? "Sin título"
        self.symbol = symbol
        let assets = AssetSource.album(id: collection.localIdentifier).fetch()
        count = assets.count
        cover = assets.lastObject
    }

    private static func smart(_ subtype: PHAssetCollectionSubtype, symbol: String) -> Album? {
        PHAssetCollection
            .fetchAssetCollections(with: .smartAlbum, subtype: subtype, options: nil)
            .firstObject
            .map { Album($0, symbol: symbol) }
    }

    /// Accesos rápidos. Favoritos aparece aunque esté vacío.
    static func pinned() -> [Album] {
        [
            smart(.smartAlbumFavorites, symbol: "heart"),
            smart(.smartAlbumRecentlyAdded, symbol: "clock"),
            smart(.smartAlbumVideos, symbol: "video"),
            smart(.smartAlbumScreenshots, symbol: "camera.viewfinder"),
        ]
        .compactMap { $0 }
        .filter { $0.count > 0 || $0.symbol == "heart" }
    }

    static func mediaTypes() -> [Album] {
        let types: [(PHAssetCollectionSubtype, String)] = [
            (.smartAlbumVideos, "video"),
            (.smartAlbumSelfPortraits, "person.crop.square"),
            (.smartAlbumLivePhotos, "livephoto"),
            (.smartAlbumDepthEffect, "camera.aperture"),
            (.smartAlbumPanoramas, "pano"),
            (.smartAlbumTimelapses, "timelapse"),
            (.smartAlbumSlomoVideos, "slowmo"),
            (.smartAlbumBursts, "square.stack.3d.down.right"),
            (.smartAlbumScreenshots, "camera.viewfinder"),
            (.smartAlbumAnimated, "square.stack.3d.forward.dottedline"),
            (.smartAlbumRAW, "camera.metering.matrix"),
        ]
        return types
            .compactMap { smart($0.0, symbol: $0.1) }
            .filter { $0.count > 0 }
    }

    static func userAlbums() -> [Album] {
        let result = PHAssetCollection.fetchAssetCollections(
            with: .album, subtype: .any, options: nil
        )
        return (0..<result.count).map {
            Album(result.object(at: $0), symbol: "rectangle.stack")
        }
    }
}
