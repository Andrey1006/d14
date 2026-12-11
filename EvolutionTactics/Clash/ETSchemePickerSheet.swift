import SwiftUI

struct ETSchemePickerSheet: View {
let etTitleKey: String
let etSelectedId: String?
let etAccent: Color
var etShowGap = false
let etOnPick: (ETScheme) -> Void

@EnvironmentObject var etStore: ETStore
@Environment(\.dismiss) private var etDismiss

private let etColumns = [
GridItem(.flexible(), spacing: ETSpace.etSmall),
GridItem(.flexible(), spacing: ETSpace.etSmall)
]

var body: some View {
ZStack {
ETColor.etNight
.ignoresSafeArea()
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
HStack {
Text(LocalizedStringKey(etTitleKey))
.font(ETFont.etDisplay(etSize: 32))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
Spacer()
Button {
etDismiss()
} label: {
Image(systemName: "xmark")
.font(.system(size: 16, weight: .bold))
.foregroundColor(ETColor.etTextMuted)
.frame(width: 40, height: 40)
.overlay(Rectangle().stroke(ETColor.etGlassStroke, lineWidth: 1))
}
.buttonStyle(ETPressStyle())
}
LazyVGrid(columns: etColumns, spacing: ETSpace.etSmall) {
ForEach(ETSchemeLibrary.etAll) { etScheme in
Button {
ETHaptics.etTick()
etOnPick(etScheme)
etDismiss()
} label: {
etTile(etScheme: etScheme)
}
.buttonStyle(ETPressStyle())
}
}
}
.padding(ETSpace.etEdge)
}
}
.preferredColorScheme(.dark)
}

func etTile(etScheme: ETScheme) -> some View {
let etSelected = etScheme.id == etSelectedId
let etBroken = etStore.etMasteredIds.contains(etScheme.id)
var etTint = ETColor.etEraInk(etEra: etScheme.etEra)
if (etSelected == true) {
etTint = etAccent
}
return VStack(alignment: .leading, spacing: 6) {
HStack {
Text("\(String(etScheme.etYear))")
.font(ETFont.etNumber(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
Spacer()
if (etBroken == true) {
Text("picker.broken.mark")
.font(.system(size: 12))
}
}
Text(etScheme.etShape)
.font(ETFont.etDisplay(etSize: 30))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(etTint)
.lineLimit(1)
.minimumScaleFactor(0.6)
Text(LocalizedStringKey(etScheme.etNameKey))
.font(ETFont.etHeadline(etSize: 15))
.foregroundColor(ETColor.etText)
.lineLimit(2)
.multilineTextAlignment(.leading)
if (etShowGap == true) {
Text(String(format: NSLocalizedString("picker.gap.format", comment: ""), Int((ETPitchReading.etGapShare(etScheme: etScheme) * 100).rounded())))
.font(ETFont.etNumber(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
if let etBest = etStore.etBestSeconds(etSchemeId: etScheme.id) {
Text(String(format: NSLocalizedString("picker.best.format", comment: ""), etBest))
.font(ETFont.etNumber(etSize: 12))
.foregroundColor(etStore.etKitColor)
}
}
Spacer(minLength: 0)
}
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
.background(etSelected ? etAccent.opacity(0.12) : ETColor.etGlassFill)
.overlay(Rectangle().stroke(etSelected ? etAccent : ETColor.etGlassStroke, lineWidth: etSelected ? 2 : 1))
.overlay(ETBracketFrame(etArm: 8).stroke(etTint, lineWidth: 2))
}
}
