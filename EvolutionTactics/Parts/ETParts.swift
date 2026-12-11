import SwiftUI
import UIKit

struct ETArtwork: View {
let etName: String
let etFallbackEmoji: String
var etTint: Color = ETColor.etNeon

var body: some View {
Rectangle()
.fill(ETColor.etNight)
.overlay(etContent)
.clipped()
.contentShape(Rectangle())
}

@ViewBuilder
private var etContent: some View {
if let etImage = UIImage(named: etName) {
Image(uiImage: etImage)
.resizable()
.scaledToFill()
} else {
ZStack {
RadialGradient(colors: [etTint.opacity(0.45), ETColor.etNight], center: .center, startRadius: 4, endRadius: 220)
Text(LocalizedStringKey(etFallbackEmoji))
.font(.system(size: 56))
}
}
}
}

struct ETEmptyState: View {
let etArtName: String
let etEmojiKey: String
let etTitleKey: String
let etBodyKey: String
let etActionKey: String
let etTint: Color
let etAction: () -> Void

var body: some View {
VStack(spacing: ETSpace.etMedium) {
ETArtwork(etName: etArtName, etFallbackEmoji: etEmojiKey, etTint: etTint)
.frame(height: 180)
.frame(maxWidth: .infinity)
.overlay(ETBracketFrame().stroke(etTint, lineWidth: 2))
Text(LocalizedStringKey(etTitleKey))
.font(ETFont.etDisplay(etSize: 30))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(ETColor.etText)
.multilineTextAlignment(.center)
Text(LocalizedStringKey(etBodyKey))
.font(ETFont.etBody(etSize: 15))
.foregroundColor(ETColor.etTextMuted)
.multilineTextAlignment(.center)
Button {
etAction()
} label: {
Text(LocalizedStringKey(etActionKey))
}
.buttonStyle(ETNeonButtonStyle(etFill: etTint))
}
.padding(ETSpace.etLarge)
.etGlassPanel(etAccent: etTint)
}
}

struct ETTextField: View {
let etPlaceholderKey: String
@Binding var etText: String
let etAccent: Color
var etLimit = 24

@FocusState private var etFocused: Bool

var body: some View {
ZStack(alignment: .leading) {
if (etText.isEmpty == true) {
Text(LocalizedStringKey(etPlaceholderKey))
.font(ETFont.etHeadline(etSize: 26))
.foregroundColor(ETColor.etTextFaint)
}
TextField("", text: $etText)
.font(ETFont.etHeadline(etSize: 26))
.foregroundColor(ETColor.etText)
.tint(etAccent)
.focused($etFocused)
.textInputAutocapitalization(.words)
.autocorrectionDisabled(true)
.submitLabel(.done)
.onChange(of: etText) { etNewText in
if (etNewText.count > etLimit) {
etText = String(etNewText.prefix(etLimit))
}
}
}
.padding(.horizontal, ETSpace.etMedium)
.padding(.vertical, 14)
.background(ETColor.etGlassFill)
.overlay(Rectangle().stroke(etFocused ? etAccent : ETColor.etGlassStroke, lineWidth: etFocused ? 2 : 1))
.overlay(alignment: .bottomLeading) {
Rectangle()
.fill(etAccent)
.frame(height: 2)
.opacity(etFocused ? 1 : 0.4)
}
.contentShape(Rectangle())
.onTapGesture {
etFocused = true
}
}
}

struct ETSwitch: View {
let etTitleKey: String
let etBodyKey: String
@Binding var etIsOn: Bool
let etAccent: Color

var body: some View {
Button {
etIsOn.toggle()
ETHaptics.etTick()
} label: {
HStack(spacing: ETSpace.etMedium) {
VStack(alignment: .leading, spacing: 4) {
Text(LocalizedStringKey(etTitleKey))
.font(ETFont.etHeadline(etSize: 18))
.foregroundColor(ETColor.etText)
Text(LocalizedStringKey(etBodyKey))
.font(ETFont.etBody(etSize: 13))
.foregroundColor(ETColor.etTextMuted)
.multilineTextAlignment(.leading)
}
Spacer()
ZStack {
Rectangle()
.fill(etIsOn ? etAccent.opacity(0.25) : ETColor.etGlassFill)
.overlay(Rectangle().stroke(etIsOn ? etAccent : ETColor.etGlassStroke, lineWidth: 1))
Rectangle()
.fill(etIsOn ? etAccent : ETColor.etTextMuted)
.frame(width: 22, height: 22)
.padding(2)
.frame(maxWidth: .infinity, alignment: etIsOn ? .trailing : .leading)
}
.frame(width: 54, height: 26)
.animation(ETMotion.etFade, value: etIsOn)
}
.padding(ETSpace.etMedium)
.contentShape(Rectangle())
}
.buttonStyle(ETPressStyle())
}
}

struct ETPlayGlyph: View {
let etPlaying: Bool

var body: some View {
if (etPlaying == true) {
Image(systemName: "pause.fill")
} else {
Image(systemName: "play.fill")
}
}
}

struct ETStatBlock: View {
let etValue: String
let etLabelKey: String
let etTint: Color

var body: some View {
VStack(alignment: .leading, spacing: 2) {
Text(etValue)
.font(ETFont.etDisplay(etSize: 40))
.tracking(ETSpace.etDisplayTracking)
.foregroundColor(etTint)
.lineLimit(1)
.minimumScaleFactor(0.6)
Text(LocalizedStringKey(etLabelKey))
.etCapsLabel()
.lineLimit(1)
.minimumScaleFactor(0.7)
}
.frame(maxWidth: .infinity, alignment: .leading)
}
}

struct ETCapsTitle: View {
let etKey: String
var etTint: Color = ETColor.etTextMuted

var body: some View {
HStack(spacing: ETSpace.etSmall) {
Rectangle()
.fill(etTint)
.frame(width: 14, height: 2)
Text(LocalizedStringKey(etKey))
.font(ETFont.etLabel(etSize: 12))
.tracking(ETSpace.etCapsTracking)
.textCase(.uppercase)
.foregroundColor(etTint)
}
}
}
