// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import AVKit
import Photos
import SwiftUI

struct VideoPage: View {
    let asset: PHAsset
    let isCurrent: Bool

    @State private var player: AVPlayer?
    @State private var didFail = false

    init(asset: PHAsset, isCurrent: Bool) {
        self.asset = asset
        self.isCurrent = isCurrent
    }

    var body: some View {
        ZStack {
            if let player {
                VideoPlayer(player: player)
            } else if didFail {
                ContentUnavailableView("No se puede reproducir", systemImage: "video.slash")
            } else {
                ProgressView()
            }
        }
        // Deja libres las barras de navegación e inferior.
        .safeAreaPadding(.vertical, 90)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task(id: asset.localIdentifier) {
            guard player == nil else { return }
            if let item = await ImageLoader.playerItem(for: asset) {
                player = AVPlayer(playerItem: item)
            } else {
                didFail = true
            }
        }
        .onChange(of: isCurrent) { _, current in
            if !current {
                player?.pause()
            }
        }
        .onDisappear {
            player?.pause()
        }
    }
}
