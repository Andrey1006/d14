import SwiftUI

struct ETEvolutionStrip: View {
static let etBarHeight: CGFloat = 120
static let etMostPlayers: CGFloat = 10

let etSchemes: [ETScheme]
let etStyleTag: Int
let etAccent: Color
let etOnPick: (String) -> Void

var body: some View {
VStack(alignment: .leading, spacing: ETSpace.etSmall) {
HStack(alignment: .bottom, spacing: 5) {
ForEach(etSchemes) { etScheme in
Button {
ETHaptics.etTick()
etOnPick(etScheme.id)
} label: {
etColumn(etScheme: etScheme)
}
.buttonStyle(ETPressStyle())
}
}
HStack(spacing: ETSpace.etMedium) {
etLegend(etKey: "eras.strip.defenders", etColor: ETColor.etDefendersBar)
etLegend(etKey: "eras.strip.midfield", etColor: ETColor.etMidfieldBar)
etLegend(etKey: "eras.strip.forwards", etColor: ETColor.etForwardsBar)
Spacer()
}
}
}

func etColumn(etScheme: ETScheme) -> some View {
let etUnit = ETEvolutionStrip.etBarHeight / ETEvolutionStrip.etMostPlayers
let etLines = etScheme.etLines
var etDefenders = 0
var etMidfield = 0
var etForwards = 0
if (etLines.count == 3) {
etDefenders = etLines[0]
etMidfield = etLines[1]
etForwards = etLines[2]
}
let etShortYear = String(String(etScheme.etYear).suffix(2))
return VStack(spacing: 3) {
Circle()
.fill(etScheme.etTag == etStyleTag ? etAccent : ETColor.etGlassStroke)
.frame(width: 5, height: 5)
VStack(spacing: 1) {
Rectangle()
.fill(ETColor.etForwardsBar)
.frame(height: CGFloat(etForwards) * etUnit)
Rectangle()
.fill(ETColor.etMidfieldBar)
.frame(height: CGFloat(etMidfield) * etUnit)
Rectangle()
.fill(ETColor.etDefendersBar)
.frame(height: CGFloat(etDefenders) * etUnit)
}
Text(etShortYear)
.font(ETFont.etNumber(etSize: 11))
.foregroundColor(ETColor.etTextMuted)
}
.frame(maxWidth: .infinity)
}

func etLegend(etKey: String, etColor: Color) -> some View {
HStack(spacing: 4) {
Rectangle()
.fill(etColor)
.frame(width: 8, height: 8)
Text(LocalizedStringKey(etKey))
.font(ETFont.etLabel(etSize: 11))
.foregroundColor(ETColor.etTextMuted)
}
}
}
