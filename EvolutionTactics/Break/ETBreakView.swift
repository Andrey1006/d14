import SwiftUI

struct ETBreakView: View {
static let etHintAfterMisses = 2
static let etGrabRadius: CGFloat = 46

@EnvironmentObject var etStore: ETStore
@EnvironmentObject var etDrill: ETDrillSession
@EnvironmentObject var etTouchline: ETTouchline

@State private var etPicking = false
@State private var etDragging = false

var body: some View {
NavigationStack {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
etTitleBlock()
if let etScheme = etDrill.etScheme {
etDrillBoard(etScheme: etScheme)
} else {
etEmpty()
}
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.top, ETSpace.etLarge)
.padding(.bottom, ETSpace.etContentBottom)
}
.scrollDisabled(etDragging)
.background(ETColor.etNight.ignoresSafeArea())
.toolbar(.hidden, for: .tabBar)
.toolbar(.hidden, for: .navigationBar)
}
.sheet(isPresented: $etPicking) {
ETSchemePickerSheet(etTitleKey: "break.picker.title", etSelectedId: etDrill.etSchemeId, etAccent: etStore.etKitColor, etShowGap: true) { etScheme in
etDrill.etLoad(etNewScheme: etScheme, etStore: etStore)
}
}
}

func etTitleBlock() -> some View {
HStack(alignment: .bottom) {
VStack(alignment: .leading, spacing: 4) {
ETCapsTitle(etKey: "break.kicker", etTint: etStore.etKitColor)
Text("break.title")
.font(ETFont.etDisplay(etSize: 48))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
}
Spacer()
Button {
ETHaptics.etTick()
etPicking = true
} label: {
Image(systemName: "square.grid.2x2")
.font(.system(size: 17, weight: .bold))
.foregroundColor(etStore.etKitColor)
.frame(width: 44, height: 44)
.overlay(Rectangle().stroke(etStore.etKitColor, lineWidth: 1))
}
.buttonStyle(ETPressStyle())
}
}

func etEmpty() -> some View {
VStack(spacing: ETSpace.etMedium) {
ETEmptyState(etArtName: "break_hero", etEmojiKey: "break.empty.emoji", etTitleKey: "break.empty.title", etBodyKey: "break.empty.body", etActionKey: "break.empty.action", etTint: etStore.etKitColor) {
if let etStart = etStore.etStartScheme {
etDrill.etLoad(etNewScheme: etStart, etStore: etStore)
}
}
Button {
etPicking = true
} label: {
Text("break.empty.choose")
}
.buttonStyle(ETGhostButtonStyle())
}
}

func etShowsHint() -> Bool {
let etLevel = etStore.etProfile?.etLevel ?? ETLevel.etSundayCoach
if (etLevel == ETLevel.etNovice) {
return true
}
if (etLevel == ETLevel.etSundayCoach) {
return etDrill.etMisses >= ETBreakView.etHintAfterMisses
}
return false
}

func etDrillBoard(etScheme: ETScheme) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
etBrief(etScheme: etScheme)
etPitch(etScheme: etScheme)
etChecklist()
if (etDrill.etState == ETDrillState.etBroken) {
etResultPanel(etScheme: etScheme)
} else {
Button {
etDrill.etRetry()
ETHaptics.etTick()
} label: {
Text("break.reset.button")
}
.buttonStyle(ETGhostButtonStyle())
}
}
}

func etBrief(etScheme: ETScheme) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
HStack(alignment: .firstTextBaseline) {
Text(etScheme.etShape)
.font(ETFont.etDisplay(etSize: 34))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etGhostPlayer)
Text(LocalizedStringKey(etScheme.etNameKey))
.font(ETFont.etHeadline(etSize: 18))
.foregroundColor(ETColor.etText)
.lineLimit(1)
.minimumScaleFactor(0.7)
Spacer()
etClock()
}
Text(LocalizedStringKey(etScheme.etDrillKey))
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etTextMuted)
.fixedSize(horizontal: false, vertical: true)
HStack(spacing: ETSpace.etMedium) {
Text(String(format: NSLocalizedString("break.misses.format", comment: ""), etDrill.etMisses))
.font(ETFont.etNumber(etSize: 13))
.foregroundColor(etDrill.etMisses > 0 ? ETColor.etRival : ETColor.etTextMuted)
Text(String(format: NSLocalizedString("picker.gap.format", comment: ""), Int((ETPitchReading.etGapShare(etScheme: etScheme) * 100).rounded())))
.font(ETFont.etNumber(etSize: 13))
.foregroundColor(ETColor.etTextMuted)
}
}
}

@ViewBuilder
func etClock() -> some View {
if (etStore.etProfile?.etLevel == ETLevel.etAnalyst && etDrill.etState != ETDrillState.etBroken) {
TimelineView(.periodic(from: etDrill.etStartedAt, by: 1)) { etTimeline in
Text(String(format: NSLocalizedString("break.clock.format", comment: ""), max(0, Int(etTimeline.date.timeIntervalSince(etDrill.etStartedAt)))))
.font(ETFont.etNumber(etSize: 16))
.foregroundColor(etStore.etKitColor)
}
}
}

func etPitch(etScheme: ETScheme) -> some View {
let etDefenders = ETPitchReading.etFlipAll(etPoints: etDrill.etDefenders)
let etSetup = ETPitchReading.etFlipAll(etPoints: etScheme.etRivalSetup)
let etBreaker = ETPitchReading.etFlip(etPoint: etDrill.etBreakerSpot)
let etCarrier = ETPitchReading.etFlip(etPoint: etScheme.etRivalCarrierSpot)
let etBroken = etDrill.etLastReading?.etIsBroken ?? false
var etRingColor = ETColor.etRival
if (etBroken == true) {
etRingColor = etStore.etKitColor
}
var etBall = etCarrier
if (etDrill.etState == ETDrillState.etBroken) {
etBall = etBreaker
}
let etHint = CGRect(x: 100 - etScheme.etHint.maxX, y: 100 - etScheme.etHint.maxY, width: etScheme.etHint.width, height: etScheme.etHint.height)
return GeometryReader { etProxy in
ZStack {
ETPitchSurface()
if (etShowsHint() == true) {
ETHintZone(etRect: etHint, etSize: etProxy.size)
}
ETLineToBreak(etLineY: 100 - etScheme.etLineY, etSize: etProxy.size, etColor: ETColor.etHintStroke)
Path { etPath in
etPath.move(to: ETPitchSurface.etPlace(etPoint: etCarrier, etSize: etProxy.size))
etPath.addLine(to: ETPitchSurface.etPlace(etPoint: etBreaker, etSize: etProxy.size))
}
.stroke(etRingColor.opacity(0.8), style: StrokeStyle(lineWidth: 2, dash: [5, 5]))
ETPlayersLayer(etPoints: etDefenders, etColor: ETColor.etGhostPlayer, etSize: etProxy.size, etHollow: true)
ETPlayersLayer(etPoints: etSetup, etColor: etStore.etKitColor, etSize: etProxy.size, etOpacity: 0.55, etSkipIndex: etScheme.etBreakerIndex)
Circle()
.stroke(etRingColor, lineWidth: 2)
.background(Circle().fill(etRingColor.opacity(0.14)))
.frame(width: ETBreakView.etGrabRadius, height: ETBreakView.etGrabRadius)
.position(ETPitchSurface.etPlace(etPoint: etBreaker, etSize: etProxy.size))
.allowsHitTesting(false)
ETPlayerMark(etNumber: etScheme.etBreakerIndex + 1, etColor: etStore.etKitColor, etMarkerSize: 26)
.position(ETPitchSurface.etPlace(etPoint: etBreaker, etSize: etProxy.size))
.allowsHitTesting(false)
ETBallMark(etPoint: etBall, etSize: etProxy.size)
.animation(ETMotion.etSlide, value: etDrill.etState)
}
.contentShape(Rectangle())
.gesture(etDragGesture(etSize: etProxy.size, etBreakerOnScreen: ETPitchSurface.etPlace(etPoint: etBreaker, etSize: etProxy.size)))
}
.aspectRatio(ETPitchSurface.etAspect, contentMode: .fit)
.overlay(ETBracketFrame(etArm: 14).stroke(etRingColor, lineWidth: 2))
.frame(maxWidth: .infinity)
}

func etDragGesture(etSize: CGSize, etBreakerOnScreen: CGPoint) -> some Gesture {
DragGesture(minimumDistance: 0)
.onChanged { etValue in
if (etDragging == false) {
let etDistance = hypot(etValue.startLocation.x - etBreakerOnScreen.x, etValue.startLocation.y - etBreakerOnScreen.y)
if (etDistance > ETBreakView.etGrabRadius || etDrill.etState != ETDrillState.etReady) {
return
}
etDragging = true
ETHaptics.etTick()
}
let etSpot = ETPitchSurface.etUnplace(etLocation: etValue.location, etSize: etSize)
etDrill.etMove(etSpot: ETPitchReading.etFlip(etPoint: etSpot))
}
.onEnded { etValue in
if (etDragging == true) {
etDragging = false
etDrill.etRelease(etStore: etStore)
}
}
}

func etChecklist() -> some View {
let etReading = etDrill.etLastReading
return HStack(spacing: 6) {
etCheck(etKey: "break.check.onside", etPassed: etReading?.etOnside ?? false)
etCheck(etKey: "break.check.line", etPassed: etReading?.etPastLine ?? false)
etCheck(etKey: "break.check.space", etPassed: etReading?.etInSpace ?? false)
etCheck(etKey: "break.check.lane", etPassed: etReading?.etLaneOpen ?? false)
}
}

func etCheck(etKey: String, etPassed: Bool) -> some View {
VStack(spacing: 4) {
if (etPassed == true) {
Text("break.check.yes")
.font(.system(size: 14))
} else {
Text("break.check.no")
.font(.system(size: 14))
}
Text(LocalizedStringKey(etKey))
.font(ETFont.etLabel(etSize: 12))
.lineLimit(1)
.minimumScaleFactor(0.7)
.foregroundColor(etPassed ? etStore.etKitColor : ETColor.etTextMuted)
}
.frame(maxWidth: .infinity)
.padding(.vertical, ETSpace.etSmall)
.background(etPassed ? etStore.etKitColor.opacity(0.1) : ETColor.etGlassFill)
.overlay(Rectangle().stroke(etPassed ? etStore.etKitColor : ETColor.etGlassStroke, lineWidth: 1))
.animation(ETMotion.etFade, value: etPassed)
}

func etResultPanel(etScheme: ETScheme) -> some View {
let etNextIndex = (ETSchemeLibrary.etIndex(etId: etScheme.id) + 1) % ETSchemeLibrary.etAll.count
let etNext = ETSchemeLibrary.etAll[etNextIndex]
return VStack(alignment: .leading, spacing: ETSpace.etMedium) {
HStack(alignment: .firstTextBaseline) {
Text("break.result.title")
.font(ETFont.etDisplay(etSize: 34))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(etStore.etKitColor)
Spacer()
Text(String(format: NSLocalizedString("break.result.time", comment: ""), etDrill.etFinishedSeconds))
.font(ETFont.etNumber(etSize: 22))
.foregroundColor(ETColor.etText)
}
Text(LocalizedStringKey(etScheme.etWeaknessKey))
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etTextMuted)
.fixedSize(horizontal: false, vertical: true)
Button {
etDrill.etLoad(etNewScheme: etNext, etStore: etStore)
} label: {
Text(String(format: NSLocalizedString("break.result.next", comment: ""), etNext.etShape))
}
.buttonStyle(ETNeonButtonStyle(etFill: etStore.etKitColor))
Button {
etTouchline.etOpenScheme(etSchemeId: etScheme.id)
} label: {
Text("break.result.watch")
}
.buttonStyle(ETGhostButtonStyle())
}
.padding(ETSpace.etMedium)
.etGlassPanel(etAccent: etStore.etKitColor)
.transition(.opacity.combined(with: .offset(y: 8)))
}
}
