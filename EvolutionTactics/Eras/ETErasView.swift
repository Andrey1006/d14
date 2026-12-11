import SwiftUI

struct ETErasView: View {
@EnvironmentObject var etStore: ETStore
@EnvironmentObject var etTouchline: ETTouchline

var body: some View {
NavigationStack(path: $etTouchline.etErasPath) {
ScrollViewReader { etReader in
ScrollView(showsIndicators: false) {
VStack(alignment: .leading, spacing: 0) {
etHero(etReader: etReader)
ForEach(ETEra.etAll, id: \.self) { etEra in
etEraSection(etEra: etEra)
}
Color.clear
.frame(height: ETSpace.etContentBottom)
}
}
}
.background(ETColor.etNight.ignoresSafeArea())
.toolbar(.hidden, for: .tabBar)
.toolbar(.hidden, for: .navigationBar)
.navigationDestination(for: String.self) { etSchemeId in
ETSchemeView(etSchemeId: etSchemeId)
}
}
}

func etHero(etReader: ScrollViewProxy) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
ETCapsTitle(etKey: "eras.hero.kicker", etTint: etStore.etKitColor)
Text("app.title.name")
.font(ETFont.etDisplay(etSize: 54))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
.lineLimit(2)
.minimumScaleFactor(0.7)
Text(String(format: NSLocalizedString("eras.hero.squad", comment: ""), etStore.etSquadName))
.font(ETFont.etBody(etSize: 15))
.foregroundColor(ETColor.etTextMuted)
ETEvolutionStrip(etSchemes: ETSchemeLibrary.etAll, etStyleTag: etStore.etProfile?.etStyleTag ?? 0, etAccent: etStore.etKitColor) { etSchemeId in
withAnimation(ETMotion.etSlide) {
etReader.scrollTo(etSchemeId, anchor: .center)
}
}
.padding(ETSpace.etMedium)
.etGlassPanel(etAccent: etStore.etKitColor)
if let etStart = etStore.etStartScheme {
etStartCard(etScheme: etStart)
}
}
.padding(.horizontal, ETSpace.etEdge)
.padding(.top, ETSpace.etLarge)
.padding(.bottom, ETSpace.etHuge)
.background(alignment: .topTrailing) {
Circle()
.fill(etStore.etKitColor.opacity(0.18))
.frame(width: 260, height: 260)
.blur(radius: 60)
.offset(x: 80, y: -60)
}
}

func etStartCard(etScheme: ETScheme) -> some View {
NavigationLink(value: etScheme.id) {
HStack(spacing: ETSpace.etMedium) {
VStack(alignment: .leading, spacing: 6) {
ETCapsTitle(etKey: "eras.start.kicker", etTint: ETColor.etInk)
Text(LocalizedStringKey(etScheme.etNameKey))
.font(ETFont.etHeadline(etSize: 24))
.foregroundColor(ETColor.etInk)
Text("eras.start.body")
.font(ETFont.etBody(etSize: 13))
.foregroundColor(ETColor.etInk.opacity(0.75))
.multilineTextAlignment(.leading)
}
Spacer()
Text(etScheme.etShape)
.font(ETFont.etDisplay(etSize: 40))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etInk)
.lineLimit(1)
.minimumScaleFactor(0.6)
}
.padding(ETSpace.etMedium)
.background(etStore.etKitColor)
.shadow(color: etStore.etKitColor.opacity(0.4), radius: 18, x: 0, y: 0)
}
.buttonStyle(ETPressStyle())
}

func etEraSection(etEra: Int) -> some View {
VStack(alignment: .leading, spacing: ETSpace.etMedium) {
ZStack(alignment: .bottomLeading) {
ETArtwork(etName: ETEra.etArtName(etEra: etEra), etFallbackEmoji: ETEra.etEmojiKey(etEra: etEra), etTint: ETColor.etEraInk(etEra: etEra))
.frame(height: 220)
.frame(maxWidth: .infinity)
LinearGradient(colors: [ETColor.etNight.opacity(0), ETColor.etNight.opacity(0.6), ETColor.etNight], startPoint: .top, endPoint: .bottom)
VStack(alignment: .leading, spacing: 4) {
Text(LocalizedStringKey(ETEra.etSpanKey(etEra: etEra)))
.font(ETFont.etNumber(etSize: 14))
.foregroundColor(ETColor.etEraInk(etEra: etEra))
Text(LocalizedStringKey(ETEra.etTitleKey(etEra: etEra)))
.font(ETFont.etDisplay(etSize: 44))
.tracking(ETSpace.etDisplayTracking)
.textCase(.uppercase)
.foregroundColor(ETColor.etText)
Text(LocalizedStringKey(ETEra.etBlurbKey(etEra: etEra)))
.font(ETFont.etBody(etSize: 14))
.foregroundColor(ETColor.etTextMuted)
.fixedSize(horizontal: false, vertical: true)
}
.padding(.horizontal, ETSpace.etEdge)
}
.frame(height: 260)
.clipped()
VStack(spacing: ETSpace.etSmall) {
ForEach(ETSchemeLibrary.etSchemes(etEra: etEra)) { etScheme in
NavigationLink(value: etScheme.id) {
ETSchemeRow(etScheme: etScheme, etAccent: ETColor.etEraInk(etEra: etEra))
}
.buttonStyle(ETPressStyle())
.id(etScheme.id)
}
}
.padding(.horizontal, ETSpace.etEdge)
}
.padding(.bottom, ETSpace.etHuge)
.background(alignment: .top) {
Rectangle()
.fill(ETColor.etEraGlow(etEra: etEra))
.frame(height: 260)
.blur(radius: ETDepth.etGlowRadius)
.offset(y: 120)
}
}
}

struct ETSchemeRow: View {
let etScheme: ETScheme
let etAccent: Color

@EnvironmentObject var etStore: ETStore

var body: some View {
HStack(spacing: ETSpace.etMedium) {
Text(etScheme.etShape)
.font(ETFont.etDisplay(etSize: 34))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(etAccent)
.frame(width: 104, alignment: .leading)
.lineLimit(1)
.minimumScaleFactor(0.6)
VStack(alignment: .leading, spacing: 4) {
Text(LocalizedStringKey(etScheme.etNameKey))
.font(ETFont.etHeadline(etSize: 19))
.foregroundColor(ETColor.etText)
HStack(spacing: 6) {
Text("\(String(etScheme.etYear))")
.font(ETFont.etNumber(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
Text(LocalizedStringKey(ETTag.etEmojiKey(etTag: etScheme.etTag)))
.font(.system(size: 11))
Text(LocalizedStringKey(ETTag.etTitleKey(etTag: etScheme.etTag)))
.font(ETFont.etLabel(etSize: 12))
.foregroundColor(ETColor.etTextMuted)
}
}
Spacer()
etBadge()
}
.padding(ETSpace.etMedium)
.etGlassPanel(etAccent: etAccent)
}

func etBadge() -> some View {
let etBroken = etStore.etMasteredIds.contains(etScheme.id)
let etStudied = etStore.etStudiedIds.contains(etScheme.id)
var etKey = "eras.badge.new"
var etTint = ETColor.etTextFaint
if (etBroken == true) {
etKey = "eras.badge.broken"
etTint = etStore.etKitColor
} else if (etStudied == true) {
etKey = "eras.badge.studied"
etTint = ETColor.etText
}
return Text(LocalizedStringKey(etKey))
.font(ETFont.etLabel(etSize: 11))
.tracking(1.2)
.textCase(.uppercase)
.foregroundColor(etTint)
.padding(.horizontal, 8)
.padding(.vertical, 4)
.overlay(Rectangle().stroke(etTint, lineWidth: 1))
}
}
