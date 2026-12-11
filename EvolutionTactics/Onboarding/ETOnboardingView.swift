import SwiftUI

struct ETOnboardingStep {
static let etSquad = 0
static let etLevel = 1
static let etStyle = 2
static let etEra = 3
static let etCount = 4
}

struct ETOnboardingView: View {
@EnvironmentObject var etStore: ETStore

@State private var etStep = ETOnboardingStep.etSquad
@State private var etName = NSLocalizedString(ETDemoSeed.etSquadNameKey, comment: "")
@State private var etKitIndex = ETDemoSeed.etKitIndex
@State private var etLevel = ETDemoSeed.etLevel
@State private var etStyle = ETDemoSeed.etStyleTag
@State private var etEra = ETDemoSeed.etStartEra

var body: some View {
let etAccent = ETColor.etKit(etIndex: etKitIndex)
return ZStack(alignment: .top) {
ETColor.etNight
.ignoresSafeArea()
Circle()
.fill(etAccent.opacity(0.2))
.frame(width: 340, height: 340)
.blur(radius: 80)
.offset(x: 120, y: -120)
VStack(alignment: .leading, spacing: 0) {
etProgressBar(etAccent: etAccent)
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
etStepContent(etAccent: etAccent)
.id(etStep)
.transition(.opacity.combined(with: .offset(y: 8)))
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.top, ETSpace.etLarge)
.padding(.bottom, ETSpace.etLarge)
}
.scrollDismissesKeyboard(.interactively)
etFooter(etAccent: etAccent)
}
}
.animation(ETMotion.etFade, value: etStep)
}

func etProgressBar(etAccent: Color) -> some View {
HStack(spacing: 4) {
ForEach(0..<ETOnboardingStep.etCount, id: \.self) { etIndex in
Rectangle()
.fill(etIndex <= etStep ? etAccent : ETColor.etGlassStroke)
.frame(height: 3)
}
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.top, ETSpace.etSmall)
}

@ViewBuilder
func etStepContent(etAccent: Color) -> some View {
if (etStep == ETOnboardingStep.etSquad) {
etSquadStep(etAccent: etAccent)
} else if (etStep == ETOnboardingStep.etLevel) {
etLevelStep(etAccent: etAccent)
} else if (etStep == ETOnboardingStep.etStyle) {
etStyleStep(etAccent: etAccent)
} else {
etEraStep(etAccent: etAccent)
}
}

func etStepTitle(etKickerKey: String, etTitleKey: String, etBodyKey: String, etAccent: Color) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
ETCapsTitle(etKey: etKickerKey, etTint: etAccent)
Text(LocalizedStringKey(etTitleKey))
.font(ETFont.etDisplay(etSize: 44))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
.fixedSize(horizontal: false, vertical: true)
Text(LocalizedStringKey(etBodyKey))
.font(ETFont.etBody(etSize: 15))
.foregroundColor(ETColor.etTextMuted)
.fixedSize(horizontal: false, vertical: true)
}
}

func etSquadStep(etAccent: Color) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
ETArtwork(etName: "onboarding_hero", etFallbackEmoji: "onboarding.hero.emoji", etTint: etAccent)
.frame(height: 190)
.frame(maxWidth: .infinity)
.overlay(ETBracketFrame(etArm: 14).stroke(etAccent, lineWidth: 2))
etStepTitle(etKickerKey: "onboarding.squad.kicker", etTitleKey: "onboarding.squad.title", etBodyKey: "onboarding.squad.body", etAccent: etAccent)
ETCapsTitle(etKey: "onboarding.squad.name.label")
ETTextField(etPlaceholderKey: "onboarding.squad.placeholder", etText: $etName, etAccent: etAccent)
ETCapsTitle(etKey: "onboarding.squad.kit.label")
ETKitPicker(etKitIndex: $etKitIndex)
}
}

func etLevelStep(etAccent: Color) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
etStepTitle(etKickerKey: "onboarding.level.kicker", etTitleKey: "onboarding.level.title", etBodyKey: "onboarding.level.body", etAccent: etAccent)
ForEach(ETLevel.etAll, id: \.self) { etValue in
ETChoiceCard(etEmojiKey: ETLevel.etEmojiKey(etLevel: etValue), etTitleKey: ETLevel.etTitleKey(etLevel: etValue), etBodyKey: ETLevel.etBlurbKey(etLevel: etValue), etSelected: etLevel == etValue, etAccent: etAccent) {
etLevel = etValue
}
}
}
}

func etStyleStep(etAccent: Color) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
etStepTitle(etKickerKey: "onboarding.style.kicker", etTitleKey: "onboarding.style.title", etBodyKey: "onboarding.style.body", etAccent: etAccent)
ForEach(ETTag.etAll, id: \.self) { etValue in
ETChoiceCard(etEmojiKey: ETTag.etEmojiKey(etTag: etValue), etTitleKey: ETTag.etTitleKey(etTag: etValue), etBodyKey: ETTag.etBlurbKey(etTag: etValue), etSelected: etStyle == etValue, etAccent: etAccent) {
etStyle = etValue
}
}
}
}

func etEraStep(etAccent: Color) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
etStepTitle(etKickerKey: "onboarding.era.kicker", etTitleKey: "onboarding.era.title", etBodyKey: "onboarding.era.body", etAccent: etAccent)
ForEach(ETEra.etAll, id: \.self) { etValue in
ETChoiceCard(etEmojiKey: ETEra.etEmojiKey(etEra: etValue), etTitleKey: ETEra.etTitleKey(etEra: etValue), etBodyKey: ETEra.etSpanKey(etEra: etValue), etSelected: etEra == etValue, etAccent: etAccent) {
etEra = etValue
}
}
if let etStart = ETSchemeLibrary.etStartScheme(etEra: etEra, etTag: etStyle) {
HStack(spacing: ETSpace.etMedium) {
Text(etStart.etShape)
.font(ETFont.etDisplay(etSize: 36))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(etAccent)
VStack(alignment: .leading, spacing: 2) {
Text("onboarding.era.preview")
.etCapsLabel()
Text(LocalizedStringKey(etStart.etNameKey))
.font(ETFont.etHeadline(etSize: 18))
.foregroundColor(ETColor.etText)
}
Spacer()
}
.padding(ETSpace.etMedium)
.etGlassPanel(etAccent: etAccent)
}
}
}

func etTrimmedName() -> String {
return etName.trimmingCharacters(in: .whitespacesAndNewlines)
}

func etFooter(etAccent: Color) -> some View {
let etCanContinue = etStep != ETOnboardingStep.etSquad || etTrimmedName().isEmpty == false
var etButtonKey = "onboarding.next"
if (etStep == ETOnboardingStep.etEra) {
etButtonKey = "onboarding.finish"
}
return HStack(spacing: ETSpace.etSmall) {
if (etStep > ETOnboardingStep.etSquad) {
Button {
etStep -= 1
ETHaptics.etTick()
} label: {
Image(systemName: "arrow.left")
.font(.system(size: 18, weight: .bold))
.foregroundColor(ETColor.etText)
.frame(width: 56, height: 54)
.overlay(Rectangle().stroke(ETColor.etGlassStroke, lineWidth: 1))
}
.buttonStyle(ETPressStyle())
}
Button {
etAdvance()
} label: {
Text(LocalizedStringKey(etButtonKey))
}
.buttonStyle(ETNeonButtonStyle(etFill: etAccent))
.disabled(etCanContinue == false)
.opacity(etCanContinue ? 1 : 0.4)
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.vertical, ETSpace.etMedium)
.background(ETColor.etNight)
}

func etAdvance() {
if (etStep < ETOnboardingStep.etEra) {
etStep += 1
ETHaptics.etTick()
return
}
let etProfile = ETProfile(etSquadName: etTrimmedName(), etKitIndex: etKitIndex, etLevel: etLevel, etStyleTag: etStyle, etStartEra: etEra, etJoinedAt: Date())
ETHaptics.etSuccess()
withAnimation(ETMotion.etSlide) {
etStore.etJoin(etNewProfile: etProfile)
}
}
}
