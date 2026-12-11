import SwiftUI

struct ETClashView: View {
@EnvironmentObject var etStore: ETStore
@EnvironmentObject var etTouchline: ETTouchline

@State private var etHomeId: String?
@State private var etAwayId: String?
@State private var etPickingHome = false
@State private var etPickingAway = false
@State private var etLoggedPair = ""

var body: some View {
NavigationStack(path: $etTouchline.etClashPath) {
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
ETCapsTitle(etKey: "clash.kicker", etTint: ETColor.etRival)
Text("clash.title")
.font(ETFont.etDisplay(etSize: 48))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
Text("clash.body")
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etTextMuted)
.fixedSize(horizontal: false, vertical: true)
HStack(spacing: ETSpace.etSmall) {
etSlot(etSchemeId: etHomeId, etLabelKey: "clash.slot.home", etTint: etStore.etKitColor) {
etPickingHome = true
}
Text("clash.versus")
.font(ETFont.etDisplay(etSize: 22))
.foregroundColor(ETColor.etTextFaint)
etSlot(etSchemeId: etAwayId, etLabelKey: "clash.slot.away", etTint: ETColor.etRival) {
etPickingAway = true
}
}
etArena()
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.top, ETSpace.etLarge)
.padding(.bottom, ETSpace.etContentBottom)
}
.background(ETColor.etNight.ignoresSafeArea())
.background(alignment: .top) {
Rectangle()
.fill(ETColor.etRivalGlow)
.frame(height: 240)
.blur(radius: ETDepth.etGlowRadius)
.offset(y: -100)
}
.toolbar(.hidden, for: .tabBar)
.toolbar(.hidden, for: .navigationBar)
.navigationDestination(for: String.self) { etSchemeId in
ETSchemeView(etSchemeId: etSchemeId)
}
}
.onAppear {
if (etHomeId == nil) {
etHomeId = etStore.etStartScheme?.id
}
}
.sheet(isPresented: $etPickingHome) {
ETSchemePickerSheet(etTitleKey: "clash.picker.home", etSelectedId: etHomeId, etAccent: etStore.etKitColor) { etScheme in
etHomeId = etScheme.id
}
}
.sheet(isPresented: $etPickingAway) {
ETSchemePickerSheet(etTitleKey: "clash.picker.away", etSelectedId: etAwayId, etAccent: ETColor.etRival) { etScheme in
etAwayId = etScheme.id
}
}
}

func etSlot(etSchemeId: String?, etLabelKey: String, etTint: Color, etAction: @escaping () -> Void) -> some View {
Button {
ETHaptics.etTick()
etAction()
} label: {
VStack(alignment: .leading, spacing: 4) {
Text(LocalizedStringKey(etLabelKey))
.etCapsLabel()
if let etId = etSchemeId, let etScheme = ETSchemeLibrary.etScheme(etId: etId) {
Text(etScheme.etShape)
.font(ETFont.etDisplay(etSize: 28))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(etTint)
.lineLimit(1)
.minimumScaleFactor(0.6)
Text(LocalizedStringKey(etScheme.etNameKey))
.font(ETFont.etLabel(etSize: 13))
.foregroundColor(ETColor.etText)
.lineLimit(1)
.minimumScaleFactor(0.7)
} else {
Text("clash.slot.empty")
.font(ETFont.etDisplay(etSize: 28))
.foregroundColor(ETColor.etTextFaint)
Text("clash.slot.tap")
.font(ETFont.etLabel(etSize: 13))
.foregroundColor(ETColor.etTextMuted)
}
}
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, alignment: .leading)
.etGlassPanel(etAccent: etTint)
}
.buttonStyle(ETPressStyle())
}

@ViewBuilder
func etArena() -> some View {
if let etHomeKey = etHomeId, let etAwayKey = etAwayId, let etHome = ETSchemeLibrary.etScheme(etId: etHomeKey), let etAway = ETSchemeLibrary.etScheme(etId: etAwayKey) {
ETClashBoard(etHome: etHome, etAway: etAway, etHomeName: etStore.etSquadName)
.id("\(etHome.id).\(etAway.id)")
etLogButton(etHome: etHome, etAway: etAway)
} else {
ETEmptyState(etArtName: "clash_empty", etEmojiKey: "clash.empty.emoji", etTitleKey: "clash.empty.title", etBodyKey: "clash.empty.body", etActionKey: "clash.empty.action", etTint: ETColor.etRival) {
if (etHomeId == nil) {
etPickingHome = true
} else {
etPickingAway = true
}
}
}
}

func etLogButton(etHome: ETScheme, etAway: ETScheme) -> some View {
let etPair = "\(etHome.id).\(etAway.id)"
let etLogged = etLoggedPair == etPair
var etKey = "clash.log.button"
if (etLogged == true) {
etKey = "clash.log.done"
}
return Button {
if (etLogged == false) {
let etResult = ETPitchReading.etReadClash(etHome: etHome, etAway: etAway)
etStore.etRecordClash(etHomeId: etHome.id, etAwayId: etAway.id, etHomeZones: etResult.etHomeZonesWon, etAwayZones: etResult.etAwayZonesWon)
etLoggedPair = etPair
ETHaptics.etSuccess()
}
} label: {
Text(LocalizedStringKey(etKey))
}
.buttonStyle(ETGhostButtonStyle(etTint: etLogged ? etStore.etKitColor : ETColor.etText))
.disabled(etLogged)
}
}
