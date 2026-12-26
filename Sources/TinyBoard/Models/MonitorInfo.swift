import CoreGraphics
import Foundation

public struct MonitorInfo: Sendable, Equatable, Identifiable {
    public let displayID: UInt32
    public let index: Int // 1-based: Screen 1, Screen 2, Screen 3
    public let localizedName: String
    public let pixelWidth: Int
    public let pixelHeight: Int
    public let isMain: Bool

    public var id: UInt32 { displayID }

    public var displayLabel: String {
        let tag = isMain ? "Main" : localizedName
        return "Screen \(index) — \(tag) (\(pixelWidth)×\(pixelHeight))"
    }

    public var shortLabel: String {
        "Screen \(index)"
    }

    public init(
        displayID: UInt32,
        index: Int,
        localizedName: String,
        pixelWidth: Int,
        pixelHeight: Int,
        isMain: Bool
    ) {
        self.displayID = displayID
        self.index = index
        self.localizedName = localizedName
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.isMain = isMain
    }
}
