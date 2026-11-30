// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Observation
import Photos

/// Estado del permiso y aviso de cambios en la fototeca.
@MainActor
@Observable
final class PhotoLibrary: NSObject, PHPhotoLibraryChangeObserver {
    private(set) var status = PHPhotoLibrary.authorizationStatus(for: .readWrite)

    /// Aumenta con cada cambio. Las vistas lo observan para volver a consultar.
    private(set) var revision = 0

    @ObservationIgnored private var isObserving = false

    func requestAccess() async {
        status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        startObservingIfAllowed()
    }

    func refreshStatus() {
        let newStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if newStatus != status {
            status = newStatus
            revision += 1
        }
        startObservingIfAllowed()
    }

    nonisolated func photoLibraryDidChange(_ changeInstance: PHChange) {
        // PhotoKit llama desde una cola en segundo plano.
        Task { @MainActor in
            self.revision += 1
        }
    }

    private func startObservingIfAllowed() {
        guard !isObserving, status == .authorized || status == .limited else { return }
        PHPhotoLibrary.shared().register(self)
        isObserving = true
    }
}
