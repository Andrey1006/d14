import SwiftUI

struct ETBracketFrame: Shape {
var etArm: CGFloat = ETSpace.etBracketArm

func path(in rect: CGRect) -> Path {
var etPath = Path()
etPath.move(to: CGPoint(x: rect.minX, y: rect.minY + etArm))
etPath.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
etPath.addLine(to: CGPoint(x: rect.minX + etArm, y: rect.minY))
etPath.move(to: CGPoint(x: rect.maxX - etArm, y: rect.minY))
etPath.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
etPath.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + etArm))
etPath.move(to: CGPoint(x: rect.maxX, y: rect.maxY - etArm))
etPath.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
etPath.addLine(to: CGPoint(x: rect.maxX - etArm, y: rect.maxY))
etPath.move(to: CGPoint(x: rect.minX + etArm, y: rect.maxY))
etPath.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
etPath.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - etArm))
return etPath
}
}

struct ETGlassPanel: ViewModifier {
var etAccent: Color = ETColor.etChalk

func body(content: Content) -> some View {
content
.background(.ultraThinMaterial)
.background(ETColor.etGlassFill)
.overlay(Rectangle().stroke(ETColor.etGlassStroke, lineWidth: ETSpace.etHair))
.overlay(ETBracketFrame().stroke(etAccent, lineWidth: 2))
.shadow(color: ETColor.etShadow, radius: ETDepth.etShadowRadius, x: 0, y: ETDepth.etShadowY)
}
}

extension View {
func etReadableColumn() -> some View {
return self
.frame(maxWidth: ETSpace.etReadableWidth)
.frame(maxWidth: .infinity)
.background(ETColor.etNight.ignoresSafeArea())
}

func etGlassPanel(etAccent: Color = ETColor.etChalk) -> some View {
return self.modifier(ETGlassPanel(etAccent: etAccent))
}

func etCapsLabel() -> some View {
return self
.font(ETFont.etLabel(etSize: 12))
.tracking(ETSpace.etCapsTracking)
.textCase(.uppercase)
.foregroundColor(ETColor.etTextMuted)
}
}
