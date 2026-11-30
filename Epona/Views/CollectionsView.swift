// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import SwiftUI

enum CollectionsRoute: Hashable {
    case album(id: String, title: String)
    case allAlbums
}

/// Pantalla de colecciones, con una disposición similar a la de Fotos.
struct CollectionsView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var pinned: [Album] = []
    @State private var userAlbums: [Album] = []
    @State private var mediaTypes: [Album] = []

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 28) {
                if !pinned.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        header("Fijado")
                        carousel(columns: pinned.map { [$0] })
                    }
                }
                if !userAlbums.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        NavigationLink(value: CollectionsRoute.allAlbums) {
                            header("Álbumes", showsChevron: true)
                        }
                        .buttonStyle(.plain)
                        carousel(columns: albumColumns)
                    }
                }
                if !mediaTypes.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        header("Tipos de contenido")
                        mediaTypeList
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Colecciones")
        .navigationDestination(for: CollectionsRoute.self) { route in
            switch route {
            case .album(let id, let title):
                AssetGridView(source: .album(id: id), title: title)
            case .allAlbums:
                AllAlbumsView()
            }
        }
        .onChange(of: library.revision, initial: true) {
            pinned = Album.pinned()
            userAlbums = Album.userAlbums()
            mediaTypes = Album.mediaTypes()
        }
    }

    /// Dos filas de álbumes cuando hay suficientes.
    private var albumColumns: [[Album]] {
        let rows = userAlbums.count > 3 ? 2 : 1
        return stride(from: 0, to: userAlbums.count, by: rows).map { start in
            Array(userAlbums[start..<min(start + rows, userAlbums.count)])
        }
    }

    private func header(_ title: String, showsChevron: Bool = false) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.title2.bold())
            if showsChevron {
                Image(systemName: "chevron.forward")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .contentShape(Rectangle())
        .accessibilityAddTraits(.isHeader)
    }

    private func carousel(columns: [[Album]]) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(columns, id: \.first?.id) { column in
                    VStack(spacing: 12) {
                        ForEach(column) { album in
                            NavigationLink(
                                value: CollectionsRoute.album(id: album.id, title: album.title)
                            ) {
                                AlbumCard(album: album)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    // En iPhone se ven dos tarjetas y parte de la siguiente.
                    .containerRelativeFrame(
                        .horizontal,
                        count: sizeClass == .compact ? 9 : 17,
                        span: sizeClass == .compact ? 4 : 3,
                        spacing: 12
                    )
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
    }

    private var mediaTypeList: some View {
        VStack(spacing: 0) {
            ForEach(mediaTypes) { album in
                NavigationLink(value: CollectionsRoute.album(id: album.id, title: album.title)) {
                    HStack(spacing: 12) {
                        Image(systemName: album.symbol)
                            .font(.title3)
                            .foregroundStyle(.tint)
                            .frame(width: 32)
                        Text(album.title)
                        Spacer()
                        Text(album.count, format: .number)
                            .foregroundStyle(.secondary)
                        Image(systemName: "chevron.forward")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if album.id != mediaTypes.last?.id {
                    Divider()
                        .padding(.leading, 44)
                }
            }
        }
        .padding(.horizontal)
    }
}
