import Foundation
import PixelCatAssistantCore

typealias CatWindowLayout = AssistantWindowLayout

extension AssistantWindowLayout {
    var size: CGSize {
        CGSize(width: width, height: height)
    }

    static var settingsPanelSize: CGSize {
        CGSize(width: settingsPanelWidth, height: settingsPanelHeight)
    }
}
