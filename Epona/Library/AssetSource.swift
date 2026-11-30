// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 tortilla de patatas

import Photos

/// Origen de los elementos que muestran la cuadrícula y el visor.
enum AssetSource: Hashable {
    case all
    case album(id: String)

    func fetch() -> PHFetchResult<PHAsset> {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]

        switch self {
        case .all:
            return PHAsset.fetchAssets(with: options)
        case .album(let id):
            let collections = PHAssetCollection.fetchAssetCollections(
                withLocalIdentifiers: [id], options: nil
            )
            guard let collection = collections.firstObject else {
                return PHAsset.fetchAssets(withLocalIdentifiers: [], options: nil)
            }
            return PHAsset.fetchAssets(in: collection, options: options)
        }
    }
}

/// Permite recorrer un `PHFetchResult` en SwiftUI sin copiarlo a un array.
struct AssetList: RandomAccessCollection {
    let result: PHFetchResult<PHAsset>

    var startIndex: Int { 0 }
    var endIndex: Int { result.count }

    subscript(position: Int) -> PHAsset {
        result.object(at: position)
    }
}
