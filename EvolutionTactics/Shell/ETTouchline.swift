import SwiftUI
import Combine

struct ETTab {
static let etEras = 0
static let etClash = 1
static let etBreak = 2
static let etLog = 3
static let etLocker = 4
static let etAll = [0, 1, 2, 3, 4]

static func etTitleKey(etTab: Int) -> String {
return "tab.\(etTab).title"
}

static func etArtName(etTab: Int) -> String {
let etNames = ["tab_eras", "tab_clash", "tab_break", "tab_log", "tab_locker"]
if (etTab >= 0 && etTab < etNames.count) {
return etNames[etTab]
}
return etNames[0]
}

static func etFallbackSymbol(etTab: Int) -> String {
let etSymbols = ["clock.arrow.circlepath", "arrow.left.arrow.right", "scope", "chart.bar.xaxis", "gearshape"]
if (etTab >= 0 && etTab < etSymbols.count) {
return etSymbols[etTab]
}
return etSymbols[0]
}
}

class ETTouchline: ObservableObject {
@Published var etSelectedTab = ETTab.etEras
@Published var etErasPath = NavigationPath()
@Published var etClashPath = NavigationPath()
@Published var etLogPath = NavigationPath()
@Published var etLockerPath = NavigationPath()

func etIsDeep() -> Bool {
if (etSelectedTab == ETTab.etEras) {
return etErasPath.isEmpty == false
}
if (etSelectedTab == ETTab.etClash) {
return etClashPath.isEmpty == false
}
if (etSelectedTab == ETTab.etLog) {
return etLogPath.isEmpty == false
}
if (etSelectedTab == ETTab.etLocker) {
return etLockerPath.isEmpty == false
}
return false
}

func etOpenScheme(etSchemeId: String) {
etErasPath = NavigationPath()
etErasPath.append(etSchemeId)
etSelectedTab = ETTab.etEras
}

func etResetPaths() {
etErasPath = NavigationPath()
etClashPath = NavigationPath()
etLogPath = NavigationPath()
etLockerPath = NavigationPath()
etSelectedTab = ETTab.etEras
}
}
