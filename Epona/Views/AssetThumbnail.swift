// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos
import SwiftUI

struct AssetThumbnail: View {
    let asset: PHAsset
    // Se reciben aparte para que SwiftUI redibuje cuando cambian.
    let isFavorite: Bool
    let modificationDate: Date?
    let showsBadges: Bool

    @Environment(\.displayScale) private var displayScale
    @State private var image: UIImage?
    @State private var side: CGFloat = 0

    private struct RequestKey: Hashable {
        let id: String
        let modificationDate: Date?
        let side: CGFloat
    }

    init(asset: PHAsset, isFavorite: Bool, modificationDate: Date?, showsBadges: Bool = true) {
        self.asset = asset
        self.isFavorite = isFavorite
        self.modificationDate = modificationDate
        self.showsBadges = showsBadges
    }

    var body: some View {
        Rectangle()
            .fill(.quaternary)
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipped()
            .contentShape(Rectangle())
            .overlay(alignment: .bottomLeading) {
                if isFavorite {
                    badge(Image(systemName: "heart.fill"))
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if showsBadges && asset.mediaType == .video {
                    badge(Text(Duration.seconds(asset.duration),
                               format: .time(pattern: .minuteSecond)))
                }
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { width in
                side = width
            }
            .task(id: RequestKey(id: asset.localIdentifier,
                                 modificationDate: modificationDate,
                                 side: side)) {
                guard side > 0 else { return }
                let pixels = side * displayScale
                for await result in ImageLoader.images(
                    for: asset,
                    targetSize: CGSize(width: pixels, height: pixels),
                    contentMode: .aspectFill
                ) {
                    image = result
                }
            }
    }

    private func badge(_ content: some View) -> some View {
        content
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white)
            .shadow(radius: 2)
            .padding(5)
    }
}
