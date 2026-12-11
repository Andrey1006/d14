import SwiftUI

extension Color {
init(etHex: UInt, etAlpha: Double = 1) {
let etRed = Double((etHex >> 16) & 0xFF) / 255
let etGreen = Double((etHex >> 8) & 0xFF) / 255
let etBlue = Double(etHex & 0xFF) / 255
self.init(.sRGB, red: etRed, green: etGreen, blue: etBlue, opacity: etAlpha)
}
}

struct ETColor {
static let etNight = Color(etHex: 0x07110E)
static let etNightDeep = Color(etHex: 0x030806)
static let etGrass = Color(etHex: 0x0B2A1E)
static let etGrassStripe = Color(etHex: 0x0E3324)
static let etChalk = Color(etHex: 0x7CFFB2, etAlpha: 0.35)
static let etChalkFaint = Color(etHex: 0x7CFFB2, etAlpha: 0.12)
static let etText = Color(etHex: 0xEAF5EE)
static let etTextMuted = Color(etHex: 0x8FA89B)
static let etTextFaint = Color(etHex: 0x8FA89B, etAlpha: 0.55)
static let etInk = Color(etHex: 0x04140C)
static let etBall = Color(etHex: 0xF5F7F2)
static let etRival = Color(etHex: 0xFF4D5E)
static let etRivalGlow = Color(etHex: 0xFF4D5E, etAlpha: 0.28)
static let etNeon = Color(etHex: 0x39FF88)
static let etGhostPlayer = Color(etHex: 0xC9D6CE)
static let etGlassStroke = Color(etHex: 0xFFFFFF, etAlpha: 0.12)
static let etGlassFill = Color(etHex: 0xFFFFFF, etAlpha: 0.04)
static let etShadow = Color(etHex: 0x000000, etAlpha: 0.45)
static let etHintZone = Color(etHex: 0xFFD23F, etAlpha: 0.18)
static let etHintStroke = Color(etHex: 0xFFD23F, etAlpha: 0.7)
static let etKits = [
Color(etHex: 0x39FF88),
Color(etHex: 0x00E5FF),
Color(etHex: 0xFFD23F),
Color(etHex: 0xFF3DA5)
]
static let etEraGlows = [
Color(etHex: 0xFFB45C, etAlpha: 0.32),
Color(etHex: 0x39FF88, etAlpha: 0.26),
Color(etHex: 0x00E5FF, etAlpha: 0.26),
Color(etHex: 0xB57CFF, etAlpha: 0.30)
]
static let etEraInks = [
Color(etHex: 0xFFB45C),
Color(etHex: 0x39FF88),
Color(etHex: 0x00E5FF),
Color(etHex: 0xB57CFF)
]
static let etDefendersBar = Color(etHex: 0x00E5FF)
static let etMidfieldBar = Color(etHex: 0x39FF88)
static let etForwardsBar = Color(etHex: 0xFF4D5E)

static func etKit(etIndex: Int) -> Color {
if (etIndex >= 0 && etIndex < etKits.count) {
return etKits[etIndex]
}
return etKits[0]
}

static func etKitTitleKey(etIndex: Int) -> String {
return "kit.\(etIndex).title"
}

static func etEraGlow(etEra: Int) -> Color {
if (etEra >= 0 && etEra < etEraGlows.count) {
return etEraGlows[etEra]
}
return etEraGlows[0]
}

static func etEraInk(etEra: Int) -> Color {
if (etEra >= 0 && etEra < etEraInks.count) {
return etEraInks[etEra]
}
return etEraInks[0]
}
}

struct ETFont {
static func etDisplay(etSize: CGFloat) -> Font {
return Font.system(size: etSize, weight: .black).width(.condensed)
}

static func etHeadline(etSize: CGFloat) -> Font {
return Font.system(size: etSize, weight: .heavy).width(.condensed)
}

static func etLabel(etSize: CGFloat) -> Font {
return Font.system(size: etSize, weight: .semibold).width(.condensed)
}

static func etBody(etSize: CGFloat) -> Font {
return Font.system(size: etSize, weight: .regular)
}

static func etNumber(etSize: CGFloat) -> Font {
return Font.system(size: etSize, weight: .bold).width(.compressed).monospacedDigit()
}
}

struct ETSpace {
static let etHair: CGFloat = 1
static let etTight: CGFloat = 6
static let etSmall: CGFloat = 10
static let etMedium: CGFloat = 16
static let etLarge: CGFloat = 24
static let etHuge: CGFloat = 40
static let etEdge: CGFloat = 20
static let etTabBarHeight: CGFloat = 64
static let etContentBottom: CGFloat = 96
static let etReadableWidth: CGFloat = 600
static let etBracketArm: CGFloat = 10
static let etDisplayTracking: CGFloat = -1.2
static let etCapsTracking: CGFloat = 2.4
}

struct ETMotion {
static let etPress = Animation.easeOut(duration: 0.12)
static let etFade = Animation.easeInOut(duration: 0.25)
static let etSlide = Animation.easeInOut(duration: 0.45)
static let etSnap = Animation.easeOut(duration: 0.35)
}

struct ETDepth {
static let etShadowRadius: CGFloat = 18
static let etShadowY: CGFloat = 8
static let etGlowRadius: CGFloat = 90
static let etPlayerShadowRadius: CGFloat = 6
}
