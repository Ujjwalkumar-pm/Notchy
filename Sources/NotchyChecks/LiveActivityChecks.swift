import Foundation
import NotchyCore

func runLiveActivityChecks() {
    let now = Date(timeIntervalSince1970: 1_000_000)
    let w = { (p: [SessionPhase], m: Date?, music: Bool) in
        liveWings(phases: p, nextMeetingStart: m, now: now, musicPlaying: music, showLeft: true, showRight: true)
    }
    check("live: nothing → bare notch", w([.idle, .done], nil, false) == nil)
    check("live: working agents counted", w([.working(tool: nil), .working(tool: "Bash"), .idle], nil, false)?.left == .agentWorking(count: 2))
    check("live: meeting in 4m 10s → 5", w([], now.addingTimeInterval(250), false)?.left == .meeting(minutes: 5))
    check("live: meeting beats agent", w([.working(tool: nil)], now.addingTimeInterval(60), false)?.left == .meeting(minutes: 1))
    check("live: meeting in 11 min not shown", w([], now.addingTimeInterval(660), false) == nil)
    check("live: meeting just started → 0", w([], now.addingTimeInterval(-30), false)?.left == .meeting(minutes: 0))
    check("live: meeting started 2 min ago gone", w([], now.addingTimeInterval(-120), false) == nil)
    check("live: music right", w([], nil, true) == LiveWings(left: nil, right: .music))
    check("live: sides switch off", liveWings(phases: [.working(tool: nil)], nextMeetingStart: nil, now: now,
                                              musicPlaying: true, showLeft: false, showRight: false) == nil)
    let f = liveWingsFrame(closed: CGRect(x: 100, y: 900, width: 180, height: 32))
    check("live: frame widened both sides", f == CGRect(x: 100 - liveWingWidth, y: 900, width: 180 + 2 * liveWingWidth, height: 32))
    check("screen: built-in picks notched", pickScreen(.builtIn, notched: 0, pointer: 1, main: 1) == 0)
    check("screen: built-in falls back to main", pickScreen(.builtIn, notched: nil, pointer: 1, main: 2) == 2)
    check("screen: mouse follows pointer", pickScreen(.mouse, notched: 0, pointer: 1, main: 0) == 1)
    check("screen: mouse without pointer screen", pickScreen(.mouse, notched: 0, pointer: nil, main: 1) == 0)
    let old = try? JSONDecoder().decode(NotchySettings.self, from: Data("{\"theme\":\"glass\"}".utf8))
    check("settings: 1.1 blob gets 1.2 defaults", old?.showOn == .builtIn && old?.approvalPeek == true
          && old?.liveLeft == false && old?.liveRight == false)
    // 1.2.1: the closed notch keeps the camera notch's size unless the user opts in again.
    let v120 = try? JSONDecoder().decode(NotchySettings.self, from: Data("{\"liveLeft\":true,\"liveRight\":true}".utf8))
    check("settings: 1.2.0 live-activity on doesn't carry over", v120?.liveLeft == false && v120?.liveRight == false)
    check("settings: default closed notch = no wings", NotchySettings.defaults.liveLeft == false && NotchySettings.defaults.liveRight == false)
    var on = NotchySettings.defaults; on.liveLeft = true
    let round = (try? JSONEncoder().encode(on)).flatMap { try? JSONDecoder().decode(NotchySettings.self, from: $0) }
    check("settings: opt-in survives a save", round?.liveLeft == true && round?.liveRight == false)
}
