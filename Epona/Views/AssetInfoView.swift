// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos
import SwiftUI

struct AssetInfoView: View {
    let asset: PHAsset

    @Environment(\.dismiss) private var dismiss

    init(asset: PHAsset) {
        self.asset = asset
    }

    var body: some View {
        NavigationStack {
            Form {
                if let name = PHAssetResource.assetResources(for: asset).first?.originalFilename {
                    LabeledContent("Nombre", value: name)
                }
                if let date = asset.creationDate {
                    LabeledContent("Fecha", value: date.formatted(date: .long, time: .shortened))
                }
                LabeledContent("Dimensiones", value: "\(asset.pixelWidth) × \(asset.pixelHeight)")
                if asset.mediaType == .video {
                    LabeledContent(
                        "Duración",
                        value: Duration.seconds(asset.duration)
                            .formatted(.time(pattern: .minuteSecond))
                    )
                }
                if let coordinate = asset.location?.coordinate {
                    LabeledContent(
                        "Ubicación",
                        value: String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude)
                    )
                }
            }
            .navigationTitle("Información")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .close) {
                        dismiss()
                    }
                }
            }
        }
    }
}
