// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos
import SwiftUI

struct PhotoPage: View {
    let asset: PHAsset
    let modificationDate: Date?

    @State private var image: UIImage?

    init(asset: PHAsset, modificationDate: Date?) {
        self.asset = asset
        self.modificationDate = modificationDate
    }

    var body: some View {
        ZStack {
            if let image {
                ZoomableImage(image: image)
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task(id: modificationDate) {
            // Límite para no agotar la memoria con fotos muy grandes.
            for await result in ImageLoader.images(
                for: asset,
                targetSize: CGSize(width: 4096, height: 4096),
                contentMode: .aspectFit
            ) {
                image = result
            }
        }
    }
}
