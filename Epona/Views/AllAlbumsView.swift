// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import SwiftUI

/// Cuadrícula con todos los álbumes del usuario.
struct AllAlbumsView: View {
    @Environment(PhotoLibrary.self) private var library
    @State private var albums: [Album] = []

    var body: some View {
        ScrollView {
            // Dos columnas en iPhone; más si hay espacio.
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 150, maximum: 240), spacing: 16)],
                spacing: 20
            ) {
                ForEach(albums) { album in
                    NavigationLink(
                        value: CollectionsRoute.album(id: album.id, title: album.title)
                    ) {
                        VStack(alignment: .leading, spacing: 4) {
                            AlbumCover(album: album)
                            Text(album.title)
                                .font(.subheadline)
                                .lineLimit(1)
                            Text(album.count, format: .number)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle("Álbumes")
        .onChange(of: library.revision, initial: true) {
            albums = Album.userAlbums()
        }
    }
}
