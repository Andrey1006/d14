import SwiftUI

struct ETPressStyle: ButtonStyle {
func makeBody(configuration: Configuration) -> some View {
configuration.label
.scaleEffect(configuration.isPressed ? 0.98 : 1)
.opacity(configuration.isPressed ? 0.8 : 1)
.animation(ETMotion.etPress, value: configuration.isPressed)
}
}

struct ETNeonButtonStyle: ButtonStyle {
var etFill: Color = ETColor.etNeon

func makeBody(configuration: Configuration) -> some View {
configuration.label
.font(ETFont.etHeadline(etSize: 18))
.tracking(1.2)
.textCase(.uppercase)
.foregroundColor(ETColor.etInk)
.frame(maxWidth: .infinity)
.padding(.vertical, ETSpace.etMedium)
.background(etFill)
.shadow(color: etFill.opacity(configuration.isPressed ? 0.1 : 0.45), radius: 14, x: 0, y: 0)
.scaleEffect(configuration.isPressed ? 0.98 : 1)
.animation(ETMotion.etPress, value: configuration.isPressed)
}
}

struct ETGhostButtonStyle: ButtonStyle {
var etTint: Color = ETColor.etText

func makeBody(configuration: Configuration) -> some View {
configuration.label
.font(ETFont.etHeadline(etSize: 16))
.tracking(1.2)
.textCase(.uppercase)
.foregroundColor(etTint)
.frame(maxWidth: .infinity)
.padding(.vertical, 14)
.background(ETColor.etGlassFill)
.overlay(Rectangle().stroke(etTint.opacity(0.5), lineWidth: ETSpace.etHair))
.overlay(ETBracketFrame(etArm: 6).stroke(etTint, lineWidth: 2))
.opacity(configuration.isPressed ? 0.7 : 1)
.scaleEffect(configuration.isPressed ? 0.98 : 1)
.animation(ETMotion.etPress, value: configuration.isPressed)
}
}
