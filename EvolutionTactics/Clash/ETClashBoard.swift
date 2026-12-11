import SwiftUI
import Combine

struct ETClashBoard: View {
static let etTickSeconds = 1.0 / 60.0
static let etFrameCount = 3

let etHome: ETScheme
let etAway: ETScheme
let etHomeName: String

@EnvironmentObject var etStore: ETStore

@State private var etProgress: CGFloat = 0
@State private var etPlaying = true
@State private var etShowZones = true

private let etClock = Timer.publish(every: ETClashBoard.etTickSeconds, on: .main, in: .common).autoconnect()

var body: some View {
let etResult = ETPitchReading.etReadClash(etHome: etHome, etAway: etAway)
return VStack(alignment: .leading, spacing: ETSpace.etMedium) {
etScoreboard(etResult: etResult)
etPitch(etResult: etResult)
etPhaseChips()
etVerdicts(etResult: etResult)
}
.onAppear {
etShowZones = etStore.etShowOverload
}
.onReceive(etClock) { etNow in
etAdvance()
}
}

func etAdvance() {
if (etPlaying == false) {
return
}
let etStep = CGFloat(ETClashBoard.etTickSeconds / ETTempo.etSeconds(etTempo: etStore.etTempo))
etProgress = (etProgress + etStep).truncatingRemainder(dividingBy: CGFloat(ETClashBoard.etFrameCount))
}

func etScoreboard(etResult: ETClashResult) -> some View {
HStack(alignment: .center, spacing: ETSpace.etMedium) {
VStack(alignment: .leading, spacing: 2) {
Text(etHomeName)
.font(ETFont.etLabel(etSize: 13))
.foregroundColor(etStore.etKitColor)
.lineLimit(1)
Text(etHome.etShape)
.font(ETFont.etHeadline(etSize: 20))
.foregroundColor(ETColor.etText)
}
Spacer()
Text("\(etResult.etHomeZonesWon)")
.font(ETFont.etDisplay(etSize: 52))
.foregroundColor(etStore.etKitColor)
Text("clash.score.divider")
.font(ETFont.etDisplay(etSize: 40))
.foregroundColor(ETColor.etTextFaint)
Text("\(etResult.etAwayZonesWon)")
.font(ETFont.etDisplay(etSize: 52))
.foregroundColor(ETColor.etRival)
Spacer()
VStack(alignment: .trailing, spacing: 2) {
Text("clash.rival.label")
.font(ETFont.etLabel(etSize: 13))
.foregroundColor(ETColor.etRival)
Text(etAway.etShape)
.font(ETFont.etHeadline(etSize: 20))
.foregroundColor(ETColor.etText)
}
}
.padding(ETSpace.etMedium)
.etGlassPanel(etAccent: etStore.etKitColor)
.overlay(alignment: .bottom) {
Text("clash.score.caption")
.etCapsLabel()
.padding(.horizontal, 8)
.background(ETColor.etNight)
.offset(y: 8)
}
}

func etPitch(etResult: ETClashResult) -> some View {
let etSegment = ETPitchReading.etSegment(etProgress: etProgress, etCount: ETClashBoard.etFrameCount)
let etHomeNow = ETPitchReading.etBlend(etFrom: etResult.etHomeFrames[etSegment.etFrom], etTo: etResult.etHomeFrames[etSegment.etTo], etAmount: etSegment.etAmount)
let etAwayNow = ETPitchReading.etBlend(etFrom: etResult.etAwayFrames[etSegment.etFrom], etTo: etResult.etAwayFrames[etSegment.etTo], etAmount: etSegment.etAmount)
let etBall = ETPitchReading.etBlendPoint(etFrom: etResult.etBalls[etSegment.etFrom], etTo: etResult.etBalls[etSegment.etTo], etAmount: etSegment.etAmount)
return GeometryReader { etProxy in
ZStack {
ETPitchSurface()
if (etShowZones == true) {
ETZoneLayer(etHomeZones: ETPitchReading.etZoneCounts(etPoints: etHomeNow), etAwayZones: ETPitchReading.etZoneCounts(etPoints: etAwayNow), etHomeColor: etStore.etKitColor, etAwayColor: ETColor.etRival)
}
ETPlayersLayer(etPoints: etAwayNow, etColor: ETColor.etRival, etSize: etProxy.size, etHollow: true, etMarkerSize: 18)
ETPlayersLayer(etPoints: etHomeNow, etColor: etStore.etKitColor, etSize: etProxy.size, etMarkerSize: 18)
ETBallMark(etPoint: etBall, etSize: etProxy.size)
}
}
.aspectRatio(ETPitchSurface.etAspect, contentMode: .fit)
.overlay(ETBracketFrame(etArm: 14).stroke(etStore.etKitColor, lineWidth: 2))
.frame(maxWidth: .infinity)
.padding(.top, ETSpace.etSmall)
}

func etPhaseChips() -> some View {
let etCurrent = ETPitchReading.etSegment(etProgress: etProgress, etCount: ETClashBoard.etFrameCount).etFrom
return HStack(spacing: 6) {
Button {
etPlaying.toggle()
ETHaptics.etTick()
} label: {
ETPlayGlyph(etPlaying: etPlaying)
.font(.system(size: 15, weight: .bold))
.foregroundColor(ETColor.etInk)
.frame(width: 44, height: 44)
.background(etStore.etKitColor)
}
.buttonStyle(ETPressStyle())
ForEach(0..<ETClashBoard.etFrameCount, id: \.self) { etPhase in
Button {
etPlaying = false
withAnimation(ETMotion.etSlide) {
etProgress = CGFloat(etPhase)
}
ETHaptics.etTick()
} label: {
Text(LocalizedStringKey(etPhaseKey(etPhase: etPhase)))
.font(ETFont.etLabel(etSize: 13))
.lineLimit(1)
.minimumScaleFactor(0.7)
.foregroundColor(etCurrent == etPhase ? ETColor.etInk : ETColor.etText)
.frame(maxWidth: .infinity)
.frame(height: 44)
.background(etCurrent == etPhase ? ETColor.etText : ETColor.etGlassFill)
.overlay(Rectangle().stroke(ETColor.etGlassStroke, lineWidth: 1))
}
.buttonStyle(ETPressStyle())
}
Button {
etShowZones.toggle()
ETHaptics.etTick()
} label: {
Image(systemName: "square.grid.3x3")
.font(.system(size: 15, weight: .bold))
.foregroundColor(etShowZones ? etStore.etKitColor : ETColor.etTextMuted)
.frame(width: 44, height: 44)
.overlay(Rectangle().stroke(etShowZones ? etStore.etKitColor : ETColor.etGlassStroke, lineWidth: 1))
}
.buttonStyle(ETPressStyle())
}
}

func etPhaseKey(etPhase: Int) -> String {
return "clash.phase.\(etPhase)"
}

func etWhenKey(etPhase: Int) -> String {
return "clash.when.\(etPhase)"
}

func etZoneKey(etZone: Int) -> String {
return "clash.zone.\(etZone)"
}

func etVerdicts(etResult: ETClashResult) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: "clash.verdict.title", etTint: ETColor.etTextMuted)
etVerdictLine(etOverload: etResult.etHomeBest, etIsHome: true)
etVerdictLine(etOverload: etResult.etAwayBest, etIsHome: false)
}
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, alignment: .leading)
.etGlassPanel(etAccent: ETColor.etChalk)
}

func etVerdictLine(etOverload: ETOverload?, etIsHome: Bool) -> some View {
var etTint = ETColor.etRival
var etSide = NSLocalizedString("clash.rival.label", comment: "")
if (etIsHome == true) {
etTint = etStore.etKitColor
etSide = etHomeName
}
var etText = String(format: NSLocalizedString("clash.verdict.none", comment: ""), etSide)
if let etOverload = etOverload {
var etMore = etOverload.etAwayCount
var etFewer = etOverload.etHomeCount
if (etIsHome == true) {
etMore = etOverload.etHomeCount
etFewer = etOverload.etAwayCount
}
let etZone = NSLocalizedString(etZoneKey(etZone: etOverload.etZone), comment: "")
let etPhase = NSLocalizedString(etWhenKey(etPhase: etOverload.etFrame), comment: "")
etText = String(format: NSLocalizedString("clash.verdict.format", comment: ""), etSide, etMore, etFewer, etZone, etPhase)
}
return HStack(alignment: .top, spacing: ETSpace.etSmall) {
Rectangle()
.fill(etTint)
.frame(width: 3)
Text(etText)
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etText)
.fixedSize(horizontal: false, vertical: true)
}
}
}
