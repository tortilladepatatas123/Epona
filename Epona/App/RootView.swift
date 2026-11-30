// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos
import SwiftUI

struct RootView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            switch library.status {
            case .authorized, .limited:
                MainTabView()
            case .notDetermined:
                ProgressView()
            default:
                AccessDeniedView()
            }
        }
        .task {
            await library.requestAccess()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                library.refreshStatus()
            }
        }
    }
}

private struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Fototeca", systemImage: "photo.on.rectangle") {
                NavigationStack {
                    AssetGridView(source: .all, title: "Fototeca")
                }
            }
            Tab("Colecciones", systemImage: "rectangle.stack") {
                NavigationStack {
                    CollectionsView()
                }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

private struct AccessDeniedView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        ContentUnavailableView {
            Label("Sin acceso a las fotos", systemImage: "lock")
        } description: {
            Text("Permite el acceso a la fototeca en Ajustes para usar Epona.")
        } actions: {
            Button("Abrir Ajustes") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
            .buttonStyle(.glassProminent)
        }
    }
}
