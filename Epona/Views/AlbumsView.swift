// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos
import SwiftUI

private struct Album: Identifiable {
    let id: String
    let title: String
    let count: Int
    let cover: PHAsset?

    init(_ collection: PHAssetCollection) {
        id = collection.localIdentifier
        title = collection.localizedTitle ?? "Sin título"
        let assets = AssetSource.album(id: collection.localIdentifier).fetch()
        count = assets.count
        cover = assets.lastObject
    }

    static func smartAlbums() -> [Album] {
        let subtypes: [PHAssetCollectionSubtype] = [
            .smartAlbumFavorites,
            .smartAlbumVideos,
            .smartAlbumSelfPortraits,
            .smartAlbumScreenshots,
            .smartAlbumPanoramas,
        ]
        return subtypes.compactMap { subtype in
            PHAssetCollection
                .fetchAssetCollections(with: .smartAlbum, subtype: subtype, options: nil)
                .firstObject
                .map { Album($0) }
        }
        .filter { $0.count > 0 }
    }

    static func userAlbums() -> [Album] {
        let result = PHAssetCollection.fetchAssetCollections(
            with: .album, subtype: .any, options: nil
        )
        return (0..<result.count).map { Album(result.object(at: $0)) }
    }
}

struct AlbumsView: View {
    @Environment(PhotoLibrary.self) private var library
    @State private var smartAlbums: [Album] = []
    @State private var userAlbums: [Album] = []

    var body: some View {
        List {
            section("Tipos y favoritos", albums: smartAlbums)
            section("Mis álbumes", albums: userAlbums)
        }
        .overlay {
            if smartAlbums.isEmpty && userAlbums.isEmpty {
                ContentUnavailableView("No hay álbumes", systemImage: "rectangle.stack")
            }
        }
        .navigationTitle("Álbumes")
        .onChange(of: library.revision, initial: true) {
            smartAlbums = Album.smartAlbums()
            userAlbums = Album.userAlbums()
        }
    }

    @ViewBuilder
    private func section(_ title: String, albums: [Album]) -> some View {
        if !albums.isEmpty {
            Section(title) {
                ForEach(albums) { album in
                    NavigationLink {
                        AssetGridView(source: .album(id: album.id), title: album.title)
                    } label: {
                        row(album)
                    }
                }
            }
        }
    }

    private func row(_ album: Album) -> some View {
        HStack(spacing: 12) {
            Group {
                if let cover = album.cover {
                    AssetThumbnail(
                        asset: cover,
                        isFavorite: false,
                        modificationDate: cover.modificationDate
                    )
                } else {
                    Rectangle().fill(.quaternary)
                }
            }
            .frame(width: 64, height: 64)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading) {
                Text(album.title)
                Text(album.count, format: .number)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
