import Foundation

/// 1.2 F1: what the closed notch shows beside the camera.
public enum LeftActivity: Equatable, Sendable {
    /// A meeting starts within `meetingSoonMinutes`; `minutes` is rounded up (0 = starting now).
    case meeting(minutes: Int)
    /// `count` agent sessions are working.
    case agentWorking(count: Int)
}

public enum RightActivity: Equatable, Sendable { case music }

public struct LiveWings: Equatable, Sendable {
    public var left: LeftActivity?
    public var right: RightActivity?
    public init(left: LeftActivity?, right: RightActivity?) { self.left = left; self.right = right }
}

public let meetingSoonMinutes = 10
/// Width of each wing beside the notch, in points.
public let liveWingWidth: Double = 40

/// The wings to show, or nil for the bare notch. A meeting about to start beats a working agent.
public func liveWings(phases: [SessionPhase], nextMeetingStart: Date?, now: Date, musicPlaying: Bool,
                      showLeft: Bool, showRight: Bool) -> LiveWings? {
    var left: LeftActivity?
    if showLeft {
        if let start = nextMeetingStart {
            let secs = start.timeIntervalSince(now)
            if secs > -60 && secs <= Double(meetingSoonMinutes * 60) {
                left = .meeting(minutes: max(0, Int((secs / 60).rounded(.up))))
            }
        }
        if left == nil {
            let working = phases.filter { if case .working = $0 { return true } else { return false } }.count
            if working > 0 { left = .agentWorking(count: working) }
        }
    }
    let right: RightActivity? = showRight && musicPlaying ? .music : nil
    return left == nil && right == nil ? nil : LiveWings(left: left, right: right)
}

/// The closed frame with wings: `liveWingWidth` added on both sides (the notch stays centred).
public func liveWingsFrame(closed: CGRect) -> CGRect {
    closed.insetBy(dx: -CGFloat(liveWingWidth), dy: 0)
}

/// 1.2 F3: the screen to use, by index. Built-in = the notched screen (else main); mouse = the
/// pointer's screen (else the built-in rule).
public func pickScreen(_ choice: ScreenChoice, notched: Int?, pointer: Int?, main: Int?) -> Int? {
    let builtIn = notched ?? main
    switch choice {
    case .builtIn: return builtIn
    case .mouse: return pointer ?? builtIn
    }
}
