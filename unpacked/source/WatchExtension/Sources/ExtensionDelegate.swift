//
//  ExtensionDelegate.swift（传统双 target 形态的 Watch Extension 入口）
//  Xcode 14+ 单 target 形态不需要此类；保留以备双 target 工程使用。
//

import WatchKit
import WatchConnectivity

class ExtensionDelegate: NSObject, WKApplicationDelegate {

    func applicationDidFinishLaunching() {
        if WCSession.isSupported() {
            WCSession.default.activate()
        }
    }

    func applicationDidBecomeActive() {}
    func applicationWillResignActive() {}
}
