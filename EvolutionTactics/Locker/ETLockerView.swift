import SwiftUI

struct ETLockerView: View {
@EnvironmentObject var etStore: ETStore
@EnvironmentObject var etTouchline: ETTouchline
@EnvironmentObject var etDrill: ETDrillSession

@State private var etEditingSquad = false
@State private var etAskingWipe = false
@State private var etAskingLeave = false

var body: some View {
NavigationStack(path: $etTouchline.etLockerPath) {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: ETSpace.etLarge) {
etHeader()
etSquadCard()
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: "locker.playback.title")
ETMetronome(etTempo: $etStore.etTempo, etAccent: etStore.etKitColor)
}
VStack(spacing: 0) {
ETSwitch(etTitleKey: "locker.haptics.title", etBodyKey: "locker.haptics.body", etIsOn: $etStore.etHapticsOn, etAccent: etStore.etKitColor)
Rectangle()
.fill(ETColor.etGlassStroke)
.frame(height: 1)
ETSwitch(etTitleKey: "locker.overload.title", etBodyKey: "locker.overload.body", etIsOn: $etStore.etShowOverload, etAccent: etStore.etKitColor)
}
.etGlassPanel(etAccent: etStore.etKitColor)
etDangerZone()
Text("locker.footer")
.font(ETFont.etBody(etSize: 12))
.foregroundColor(ETColor.etTextFaint)
.frame(maxWidth: .infinity, alignment: .center)
.multilineTextAlignment(.center)
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.top, ETSpace.etLarge)
.padding(.bottom, ETSpace.etContentBottom)
}
.background(ETColor.etNight.ignoresSafeArea())
.toolbar(.hidden, for: .tabBar)
.toolbar(.hidden, for: .navigationBar)
}
.sheet(isPresented: $etEditingSquad) {
ETSquadEditSheet()
}
.alert("locker.wipe.alert.title", isPresented: $etAskingWipe) {
Button("locker.wipe.alert.confirm", role: .destructive) {
etDrill.etForget()
etStore.etWipeHistory()
ETHaptics.etThump()
}
Button("common.cancel", role: .cancel) {
}
} message: {
Text("locker.wipe.alert.body")
}
.alert("locker.leave.alert.title", isPresented: $etAskingLeave) {
Button("locker.leave.alert.confirm", role: .destructive) {
etDrill.etForget()
etTouchline.etResetPaths()
etStore.etLeaveClub()
ETHaptics.etThump()
}
Button("common.cancel", role: .cancel) {
}
} message: {
Text("locker.leave.alert.body")
}
}

func etHeader() -> some View {
ZStack(alignment: .bottomLeading) {
ETArtwork(etName: "locker_header", etFallbackEmoji: "locker.emoji", etTint: etStore.etKitColor)
.frame(height: 160)
.frame(maxWidth: .infinity)
.opacity(0.7)
LinearGradient(colors: [ETColor.etNight.opacity(0), ETColor.etNight], startPoint: .top, endPoint: .bottom)
VStack(alignment: .leading, spacing: 4) {
ETCapsTitle(etKey: "locker.kicker", etTint: etStore.etKitColor)
Text("locker.title")
.font(ETFont.etDisplay(etSize: 48))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
}
}
.frame(height: 160)
.clipped()
}

func etSquadCard() -> some View {
Button {
etEditingSquad = true
ETHaptics.etTick()
} label: {
HStack(spacing: ETSpace.etMedium) {
Rectangle()
.fill(etStore.etKitColor)
.frame(width: 56, height: 56)
.overlay(ETPlayerMark(etNumber: 10, etColor: ETColor.etInk, etHollow: true, etMarkerSize: 28))
VStack(alignment: .leading, spacing: 4) {
Text(etStore.etSquadName)
.font(ETFont.etHeadline(etSize: 22))
.foregroundColor(ETColor.etText)
.lineLimit(1)
HStack(spacing: 6) {
Text(LocalizedStringKey(ETLevel.etTitleKey(etLevel: etStore.etProfile?.etLevel ?? ETLevel.etSundayCoach)))
Text("locker.squad.dot")
Text(LocalizedStringKey(ETTag.etTitleKey(etTag: etStore.etProfile?.etStyleTag ?? ETTag.etControl)))
}
.font(ETFont.etLabel(etSize: 13))
.foregroundColor(ETColor.etTextMuted)
}
Spacer()
Text("locker.squad.edit")
.font(ETFont.etLabel(etSize: 13))
.tracking(1.2)
.textCase(.uppercase)
.foregroundColor(etStore.etKitColor)
}
.padding(ETSpace.etMedium)
.etGlassPanel(etAccent: etStore.etKitColor)
}
.buttonStyle(ETPressStyle())
}

func etDangerZone() -> some View {
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: "locker.danger.title", etTint: ETColor.etRival)
Button {
etAskingWipe = true
} label: {
Text("locker.wipe.button")
}
.buttonStyle(ETGhostButtonStyle(etTint: ETColor.etRival))
.disabled(etStore.etHasHistory == false)
.opacity(etStore.etHasHistory ? 1 : 0.4)
Text("locker.wipe.body")
.font(ETFont.etBody(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
Button {
etAskingLeave = true
} label: {
Text("locker.leave.button")
}
.buttonStyle(ETGhostButtonStyle(etTint: ETColor.etRival))
.padding(.top, ETSpace.etSmall)
Text("locker.leave.body")
.font(ETFont.etBody(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
}
}
}

struct ETSquadEditSheet: View {
@EnvironmentObject var etStore: ETStore
@Environment(\.dismiss) private var etDismiss

@State private var etName = ""
@State private var etKitIndex = 0
@State private var etLevel = ETLevel.etSundayCoach
@State private var etStyle = ETTag.etControl

var body: some View {
ZStack {
ETColor.etNight
.ignoresSafeArea()
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
Text("squad.edit.title")
.font(ETFont.etDisplay(etSize: 34))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
ETCapsTitle(etKey: "onboarding.squad.name.label")
ETTextField(etPlaceholderKey: "onboarding.squad.placeholder", etText: $etName, etAccent: ETColor.etKit(etIndex: etKitIndex))
ETCapsTitle(etKey: "onboarding.squad.kit.label")
ETKitPicker(etKitIndex: $etKitIndex)
ETCapsTitle(etKey: "onboarding.level.title")
ForEach(ETLevel.etAll, id: \.self) { etValue in
ETChoiceCard(etEmojiKey: ETLevel.etEmojiKey(etLevel: etValue), etTitleKey: ETLevel.etTitleKey(etLevel: etValue), etBodyKey: ETLevel.etBlurbKey(etLevel: etValue), etSelected: etLevel == etValue, etAccent: ETColor.etKit(etIndex: etKitIndex)) {
etLevel = etValue
}
}
ETCapsTitle(etKey: "onboarding.style.title")
ForEach(ETTag.etAll, id: \.self) { etValue in
ETChoiceCard(etEmojiKey: ETTag.etEmojiKey(etTag: etValue), etTitleKey: ETTag.etTitleKey(etTag: etValue), etBodyKey: ETTag.etBlurbKey(etTag: etValue), etSelected: etStyle == etValue, etAccent: ETColor.etKit(etIndex: etKitIndex)) {
etStyle = etValue
}
}
Button {
etSave()
} label: {
Text("squad.edit.save")
}
.buttonStyle(ETNeonButtonStyle(etFill: ETColor.etKit(etIndex: etKitIndex)))
.disabled(etTrimmedName().isEmpty)
.opacity(etTrimmedName().isEmpty ? 0.4 : 1)
}
.padding(ETSpace.etEdge)
}
.scrollDismissesKeyboard(.interactively)
}
.preferredColorScheme(.dark)
.onAppear {
if let etProfile = etStore.etProfile {
etName = etProfile.etSquadName
etKitIndex = etProfile.etKitIndex
etLevel = etProfile.etLevel
etStyle = etProfile.etStyleTag
}
}
}

func etTrimmedName() -> String {
return etName.trimmingCharacters(in: .whitespacesAndNewlines)
}

func etSave() {
if let etProfile = etStore.etProfile {
var etUpdated = etProfile
etUpdated.etSquadName = etTrimmedName()
etUpdated.etKitIndex = etKitIndex
etUpdated.etLevel = etLevel
etUpdated.etStyleTag = etStyle
etStore.etUpdateProfile(etNewProfile: etUpdated)
}
ETHaptics.etSuccess()
etDismiss()
}
}
