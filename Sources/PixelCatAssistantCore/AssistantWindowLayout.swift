import Foundation

public enum AssistantWindowLayout {
    case catOnly
    case settings
    case goodbye

    /// 小猫区域的固定高度（在两种模式下保持一致）
    /// 猫本身约 60pt（scale=5 × 12行），加气泡余量约 80pt，底部安全间距 8pt，共 148pt
    public static let catAreaHeight: Double = 148
    /// 猫脚距 Dock 上沿的安全间距（防止脚被 Dock 遮住）
    public static let catBottomPadding: Double = 8
    /// 小猫区域宽度（巡逻巡逻的水平范围）
    public static let catAreaWidth: Double = 640
    /// 设置面板内容宽度
    public static let settingsPanelWidth: Double = 460
    /// 设置面板内容高度
    public static let settingsPanelHeight: Double = 660
    /// 设置模式窗口的宽度（面板宽 + 左右边距各 20）
    public static let settingsWindowWidth: Double = settingsPanelWidth + 40
    /// 退出确认气泡高度（标题 + 按钮 + padding）
    public static let goodbyeBubbleHeight: Double = 100

    public var width: Double {
        switch self {
        case .catOnly:
            return Self.catAreaWidth
        case .settings:
            // 设置模式窗口宽度以面板宽度为准
            return Self.settingsWindowWidth
        case .goodbye:
            return Self.catAreaWidth
        }
    }

    public var height: Double {
        switch self {
        case .catOnly:
            return Self.catAreaHeight
        case .settings:
            // 高度 = 小猫区域 + 设置面板高度，小猫始终展示在底部，设置面板展示在其上方
            return Self.catAreaHeight + Self.settingsPanelHeight
        case .goodbye:
            // 高度 = 小猫区域 + 气泡高度 + 间距
            return Self.catAreaHeight + Self.goodbyeBubbleHeight + 8
        }
    }
}
