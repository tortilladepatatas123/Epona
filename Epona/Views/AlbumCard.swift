// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos
import SwiftUI

/// Portada cuadrada de un álbum.
struct AlbumCover: View {
    let album: Album

    var body: some View {
        Group {
            if let cover = album.cover {
                AssetThumbnail(
                    asset: cover,
                    isFavorite: false,
                    modificationDate: cover.modificationDate,
                    showsBadges: false
                )
            } else {
                Rectangle()
                    .fill(.quaternary)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay {
                        Image(systemName: album.symbol)
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

/// Tarjeta con el título sobre la portada, para los carruseles.
struct AlbumCard: View {
    let album: Album

    var body: some View {
        AlbumCover(album: album)
            .overlay(alignment: .bottomLeading) {
                Text(album.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 24)
                    .background {
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                    .clipShape(
                        UnevenRoundedRectangle(
                            bottomLeadingRadius: 18,
                            bottomTrailingRadius: 18,
                            style: .continuous
                        )
                    )
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(album.title), \(album.count) elementos")
    }
}
