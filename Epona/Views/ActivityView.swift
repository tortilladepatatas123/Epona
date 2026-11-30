// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import SwiftUI
import UIKit

struct SharedFile: Identifiable {
    let url: URL
    var id: URL { url }
}

/// Hoja de compartir del sistema.
struct ActivityView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
