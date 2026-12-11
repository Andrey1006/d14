import SwiftUI
import Combine

struct ETSchemeView: View {
static let etTickSeconds = 1.0 / 60.0
static let etStudyFrame = ETFrame.etBreak

let etSchemeId: String

@EnvironmentObject var etStore: ETStore
@EnvironmentObject var etTouchline: ETTouchline
@EnvironmentObject var etDrill: ETDrillSession

@State private var etProgress: CGFloat = 0
@State private var etPlaying = true

private let etClock = Timer.publish(every: ETSchemeView.etTickSeconds, on: .main, in: .common).autoconnect()

var body: some View {
ZStack {
ETColor.etNight
.ignoresSafeArea()
if let etScheme = ETSchemeLibrary.etScheme(etId: etSchemeId) {
etContent(etScheme: etScheme)
} else {
Text("scheme.missing")
.font(ETFont.etHeadline(etSize: 22))
.foregroundColor(ETColor.etTextMuted)
}
}
.navigationBarTitleDisplayMode(.inline)
.toolbar(.hidden, for: .tabBar)
.toolbarBackground(ETColor.etNight, for: .navigationBar)
.toolbarColorScheme(.dark, for: .navigationBar)
.onReceive(etClock) { etNow in
etAdvance()
}
.onChange(of: etCurrentFrame()) { etFrame in
if (etFrame == ETSchemeView.etStudyFrame) {
etStore.etRecordStudy(etSchemeId: etSchemeId)
}
}
}

func etCurrentFrame() -> Int {
return ETPitchReading.etSegment(etProgress: etProgress, etCount: ETFrame.etCount).etFrom
}

func etAdvance() {
if (etPlaying == false) {
return
}
let etStep = CGFloat(ETSchemeView.etTickSeconds / ETTempo.etSeconds(etTempo: etStore.etTempo))
etProgress = (etProgress + etStep).truncatingRemainder(dividingBy: CGFloat(ETFrame.etCount))
}

func etContent(etScheme: ETScheme) -> some View {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: 0) {
etHeader(etScheme: etScheme)
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
etStage(etScheme: etScheme)
etControls()
etCaption(etScheme: etScheme)
etVerdicts(etScheme: etScheme)
etBrokenBy(etScheme: etScheme)
Button {
etDrill.etLoad(etNewScheme: etScheme, etStore: etStore)
etTouchline.etSelectedTab = ETTab.etBreak
} label: {
Text("scheme.break.button")
}
.buttonStyle(ETNeonButtonStyle(etFill: etStore.etKitColor))
.padding(.top, ETSpace.etSmall)
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.bottom, ETSpace.etHuge)
}
}
}

func etHeader(etScheme: ETScheme) -> some View {
ZStack(alignment: .bottomLeading) {
ETArtwork(etName: ETEra.etArtName(etEra: etScheme.etEra), etFallbackEmoji: ETEra.etEmojiKey(etEra: etScheme.etEra), etTint: ETColor.etEraInk(etEra: etScheme.etEra))
.frame(height: 210)
.frame(maxWidth: .infinity)
.opacity(0.55)
LinearGradient(colors: [ETColor.etNight.opacity(0), ETColor.etNight], startPoint: .top, endPoint: .bottom)
VStack(alignment: .leading, spacing: 4) {
HStack(spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: ETEra.etTitleKey(etEra: etScheme.etEra), etTint: ETColor.etEraInk(etEra: etScheme.etEra))
Text("\(String(etScheme.etYear))")
.font(ETFont.etNumber(etSize: 13))
.foregroundColor(ETColor.etTextMuted)
}
Text(etScheme.etShape)
.font(ETFont.etDisplay(etSize: 76))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(etStore.etKitColor)
.shadow(color: etStore.etKitColor.opacity(0.5), radius: 16, x: 0, y: 0)
Text(LocalizedStringKey(etScheme.etNameKey))
.font(ETFont.etHeadline(etSize: 28))
.foregroundColor(ETColor.etText)
HStack(spacing: 6) {
Text(LocalizedStringKey(ETTag.etEmojiKey(etTag: etScheme.etTag)))
Text(LocalizedStringKey(ETTag.etTitleKey(etTag: etScheme.etTag)))
.etCapsLabel()
}
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.bottom, ETSpace.etMedium)
}
.frame(height: 260)
.clipped()
}

func etStage(etScheme: ETScheme) -> some View {
let etSegment = ETPitchReading.etSegment(etProgress: etProgress, etCount: ETFrame.etCount)
let etHome = ETPitchReading.etBlend(etFrom: etScheme.etFrame(etIndex: etSegment.etFrom), etTo: etScheme.etFrame(etIndex: etSegment.etTo), etAmount: etSegment.etAmount)
let etRivalFrames = [etScheme.etRivalSetup, etScheme.etRivalSetup, etScheme.etRivalSetup, etScheme.etRivalSetup, etScheme.etRivalBreak]
let etRivalOpacities: [Double] = [0, 0, 0, 1, 1]
let etRival = ETPitchReading.etBlend(etFrom: etRivalFrames[etSegment.etFrom], etTo: etRivalFrames[etSegment.etTo], etAmount: etSegment.etAmount)
let etRivalOpacity = etRivalOpacities[etSegment.etFrom] + (etRivalOpacities[etSegment.etTo] - etRivalOpacities[etSegment.etFrom]) * Double(etSegment.etAmount)
let etBall = ETPitchReading.etBlendPoint(etFrom: etScheme.etBall(etIndex: etSegment.etFrom), etTo: etScheme.etBall(etIndex: etSegment.etTo), etAmount: etSegment.etAmount)
let etArrowOpacity = Double(1 - etSegment.etAmount)
return GeometryReader { etProxy in
ZStack {
ETPitchSurface()
ETRunArrows(etFrom: etHome, etTo: etScheme.etFrame(etIndex: etSegment.etTo), etColor: etStore.etKitColor, etSize: etProxy.size, etOpacity: etArrowOpacity)
ETRunArrows(etFrom: etRival, etTo: etRivalFrames[etSegment.etTo], etColor: ETColor.etRival, etSize: etProxy.size, etOpacity: etArrowOpacity * etRivalOpacity)
ETPlayersLayer(etPoints: etRival, etColor: ETColor.etRival, etSize: etProxy.size, etOpacity: etRivalOpacity, etHollow: true)
ETPlayersLayer(etPoints: etHome, etColor: etStore.etKitColor, etSize: etProxy.size)
ETBallMark(etPoint: etBall, etSize: etProxy.size)
}
}
.aspectRatio(ETPitchSurface.etAspect, contentMode: .fit)
.overlay(ETBracketFrame(etArm: 14).stroke(etStore.etKitColor, lineWidth: 2))
.frame(maxWidth: .infinity)
}

func etControls() -> some View {
HStack(spacing: ETSpace.etSmall) {
Button {
etPlaying.toggle()
ETHaptics.etTick()
} label: {
ETPlayGlyph(etPlaying: etPlaying)
.font(.system(size: 20, weight: .bold))
.foregroundColor(ETColor.etInk)
.frame(width: ETFilmStrip.etHeight, height: ETFilmStrip.etHeight)
.background(etStore.etKitColor)
}
.buttonStyle(ETPressStyle())
ETFilmStrip(etProgress: $etProgress, etTitleKeys: ETFrame.etAllTitleKeys(), etAccent: etStore.etKitColor, etOnScrubStart: {
etPlaying = false
})
}
}

func etCaption(etScheme: ETScheme) -> some View {
let etFrame = etCurrentFrame()
var etAccent = etStore.etKitColor
if (etFrame >= ETFrame.etCrack) {
etAccent = ETColor.etRival
}
return VStack(alignment: .leading, spacing: ETSpace.etSmall) {
HStack {
ETCapsTitle(etKey: ETFrame.etTitleKey(etFrame: etFrame), etTint: etAccent)
Spacer()
Text("\(etFrame + 1)/\(ETFrame.etCount)")
.font(ETFont.etNumber(etSize: 13))
.foregroundColor(ETColor.etTextMuted)
}
Text(LocalizedStringKey(etScheme.etNoteKey(etFrame: etFrame)))
.font(ETFont.etBody(etSize: 15))
.foregroundColor(ETColor.etText)
.fixedSize(horizontal: false, vertical: true)
.id(etFrame)
.transition(.opacity)
}
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, alignment: .leading)
.etGlassPanel(etAccent: etAccent)
.animation(ETMotion.etFade, value: etFrame)
}

func etVerdicts(etScheme: ETScheme) -> some View {
HStack(alignment: .top, spacing: ETSpace.etSmall) {
etVerdictPanel(etTitleKey: "scheme.strength.title", etEmojiKey: "scheme.strength.emoji", etBodyKey: etScheme.etStrengthKey, etTint: etStore.etKitColor)
etVerdictPanel(etTitleKey: "scheme.weakness.title", etEmojiKey: "scheme.weakness.emoji", etBodyKey: etScheme.etWeaknessKey, etTint: ETColor.etRival)
}
}

func etVerdictPanel(etTitleKey: String, etEmojiKey: String, etBodyKey: String, etTint: Color) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
HStack(spacing: 6) {
Text(LocalizedStringKey(etEmojiKey))
Text(LocalizedStringKey(etTitleKey))
.font(ETFont.etLabel(etSize: 12))
.tracking(ETSpace.etCapsTracking)
.textCase(.uppercase)
.foregroundColor(etTint)
}
Text(LocalizedStringKey(etBodyKey))
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etText)
.fixedSize(horizontal: false, vertical: true)
Spacer(minLength: 0)
}
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
.etGlassPanel(etAccent: etTint)
}

func etBrokenBy(etScheme: ETScheme) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: "scheme.brokenby.title", etTint: ETColor.etRival)
if let etBreaker = ETSchemeLibrary.etScheme(etId: etScheme.etBrokenById) {
NavigationLink(value: etBreaker.id) {
HStack(spacing: ETSpace.etMedium) {
Text(etBreaker.etShape)
.font(ETFont.etDisplay(etSize: 34))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etRival)
VStack(alignment: .leading, spacing: 2) {
Text(LocalizedStringKey(etBreaker.etNameKey))
.font(ETFont.etHeadline(etSize: 18))
.foregroundColor(ETColor.etText)
Text("\(String(etBreaker.etYear))")
.font(ETFont.etNumber(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
}
Spacer()
Image(systemName: "arrow.right")
.font(.system(size: 18, weight: .bold))
.foregroundColor(ETColor.etRival)
}
.padding(ETSpace.etMedium)
.etGlassPanel(etAccent: ETColor.etRival)
}
.buttonStyle(ETPressStyle())
} else {
Text("scheme.brokenby.none")
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etTextMuted)
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, alignment: .leading)
.etGlassPanel(etAccent: ETColor.etRival)
}
}
}
}
