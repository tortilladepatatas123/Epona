// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import SwiftUI

@main
struct EponaApp: App {
    @State private var library = PhotoLibrary()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
        }
    }
}
