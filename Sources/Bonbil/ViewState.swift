import SwiftUI

/// Di SDK baru `@State` adalah makro yang plugin-nya hanya ada di Xcode.
/// Alias ini memakai property wrapper-nya langsung, sehingga cukup Command Line Tools.
typealias ViewState<Value> = SwiftUI.State<Value>
