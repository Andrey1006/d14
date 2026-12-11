import SwiftUI

struct ETKitPicker: View {
@Binding var etKitIndex: Int

var body: some View {
HStack(spacing: ETSpace.etSmall) {
ForEach(ETColor.etKits.indices, id: \.self) { etIndex in
Button {
etKitIndex = etIndex
ETHaptics.etTick()
} label: {
etSwatch(etIndex: etIndex)
}
.buttonStyle(ETPressStyle())
}
}
}

func etSwatch(etIndex: Int) -> some View {
let etColor = ETColor.etKit(etIndex: etIndex)
let etSelected = etIndex == etKitIndex
return VStack(spacing: 6) {
ZStack {
Rectangle()
.fill(etColor)
.frame(height: 54)
.shadow(color: etColor.opacity(etSelected ? 0.7 : 0), radius: 12, x: 0, y: 0)
ETPlayerMark(etNumber: 10, etColor: ETColor.etInk, etHollow: true, etMarkerSize: 26)
.opacity(etSelected ? 1 : 0)
}
Text(LocalizedStringKey(ETColor.etKitTitleKey(etIndex: etIndex)))
.font(ETFont.etLabel(etSize: 12))
.foregroundColor(etSelected ? etColor : ETColor.etTextMuted)
}
.padding(4)
.overlay(ETBracketFrame(etArm: 8).stroke(etSelected ? etColor : ETColor.etGlassStroke, lineWidth: 2))
.frame(maxWidth: .infinity)
}
}

struct ETChoiceCard: View {
let etEmojiKey: String
let etTitleKey: String
let etBodyKey: String
let etSelected: Bool
let etAccent: Color
let etAction: () -> Void

var body: some View {
Button {
ETHaptics.etTick()
etAction()
} label: {
HStack(alignment: .top, spacing: ETSpace.etMedium) {
Text(LocalizedStringKey(etEmojiKey))
.font(.system(size: 28))
VStack(alignment: .leading, spacing: 4) {
Text(LocalizedStringKey(etTitleKey))
.font(ETFont.etHeadline(etSize: 20))
.foregroundColor(etSelected ? etAccent : ETColor.etText)
Text(LocalizedStringKey(etBodyKey))
.font(ETFont.etBody(etSize: 13))
.foregroundColor(ETColor.etTextMuted)
.multilineTextAlignment(.leading)
.fixedSize(horizontal: false, vertical: true)
}
Spacer(minLength: 0)
Rectangle()
.fill(etSelected ? etAccent : ETColor.etGlassFill)
.frame(width: 14, height: 14)
.overlay(Rectangle().stroke(etSelected ? etAccent : ETColor.etGlassStroke, lineWidth: 1))
}
.padding(ETSpace.etMedium)
.frame(maxWidth: .infinity, alignment: .leading)
.background(etSelected ? etAccent.opacity(0.08) : ETColor.etGlassFill)
.overlay(Rectangle().stroke(etSelected ? etAccent : ETColor.etGlassStroke, lineWidth: etSelected ? 2 : 1))
}
.buttonStyle(ETPressStyle())
}
}

struct ETMetronome: View {
@Binding var etTempo: Int
let etAccent: Color

var body: some View {
HStack(spacing: 6) {
ForEach(ETTempo.etAll, id: \.self) { etValue in
Button {
etTempo = etValue
ETHaptics.etTick()
} label: {
VStack(spacing: 8) {
HStack(spacing: 4) {
ForEach(0...etValue, id: \.self) { etBeat in
Rectangle()
.fill(etTempo == etValue ? etAccent : ETColor.etTextFaint)
.frame(width: 6, height: 14 + CGFloat(etBeat) * 5)
}
}
.frame(height: 26, alignment: .bottom)
Text(LocalizedStringKey(ETTempo.etTitleKey(etTempo: etValue)))
.font(ETFont.etLabel(etSize: 13))
.foregroundColor(etTempo == etValue ? etAccent : ETColor.etTextMuted)
}
.frame(maxWidth: .infinity)
.padding(.vertical, ETSpace.etSmall)
.background(etTempo == etValue ? etAccent.opacity(0.1) : ETColor.etGlassFill)
.overlay(Rectangle().stroke(etTempo == etValue ? etAccent : ETColor.etGlassStroke, lineWidth: 1))
}
.buttonStyle(ETPressStyle())
}
}
}
}
