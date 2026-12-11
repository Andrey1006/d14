import SwiftUI

struct ETFilmStrip: View {
static let etHeight: CGFloat = 62
static let etSprocketCount = 22

@Binding var etProgress: CGFloat
let etTitleKeys: [String]
let etAccent: Color
var etOnScrubStart: () -> Void = {
}

@State private var etLastFrame = -1

var body: some View {
GeometryReader { etProxy in
ZStack(alignment: .topLeading) {
Rectangle()
.fill(ETColor.etNightDeep)
VStack(spacing: 0) {
etSprocketRow()
HStack(spacing: 0) {
ForEach(etTitleKeys.indices, id: \.self) { etIndex in
etCell(etIndex: etIndex)
}
}
etSprocketRow()
}
Rectangle()
.fill(etAccent)
.frame(width: 2, height: ETFilmStrip.etHeight)
.shadow(color: etAccent, radius: 6, x: 0, y: 0)
.offset(x: etPlayheadX(etWidth: etProxy.size.width))
}
.contentShape(Rectangle())
.gesture(DragGesture(minimumDistance: 0).onChanged { etValue in
etScrub(etX: etValue.location.x, etWidth: etProxy.size.width)
})
}
.frame(height: ETFilmStrip.etHeight)
.overlay(Rectangle().stroke(ETColor.etGlassStroke, lineWidth: ETSpace.etHair))
}

func etSprocketRow() -> some View {
HStack(spacing: 0) {
ForEach(0..<ETFilmStrip.etSprocketCount, id: \.self) { etIndex in
Rectangle()
.fill(ETColor.etTextFaint.opacity(0.35))
.frame(width: 5, height: 4)
.frame(maxWidth: .infinity)
}
}
.frame(height: 12)
}

func etCell(etIndex: Int) -> some View {
let etCount = max(1, etTitleKeys.count)
let etWrapped = etWrappedProgress(etCount: etCount)
let etIsCurrent = Int(etWrapped) == etIndex
return VStack(alignment: .leading, spacing: 2) {
Text("\(etIndex + 1)")
.font(ETFont.etNumber(etSize: 11))
.foregroundColor(etIsCurrent ? etAccent : ETColor.etTextFaint)
Text(LocalizedStringKey(etTitleKeys[etIndex]))
.font(ETFont.etLabel(etSize: 11))
.lineLimit(1)
.minimumScaleFactor(0.7)
.foregroundColor(etIsCurrent ? ETColor.etText : ETColor.etTextMuted)
}
.padding(.horizontal, 6)
.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
.background(etIsCurrent ? ETColor.etGlassFill : ETColor.etNightDeep)
.overlay(Rectangle().stroke(ETColor.etGlassStroke, lineWidth: ETSpace.etHair))
}

func etWrappedProgress(etCount: Int) -> CGFloat {
let etTotal = CGFloat(etCount)
var etWrapped = etProgress.truncatingRemainder(dividingBy: etTotal)
if (etWrapped < 0) {
etWrapped += etTotal
}
return etWrapped
}

func etPlayheadX(etWidth: CGFloat) -> CGFloat {
let etCount = max(1, etTitleKeys.count)
return etWrappedProgress(etCount: etCount) / CGFloat(etCount) * etWidth
}

func etScrub(etX: CGFloat, etWidth: CGFloat) {
if (etWidth <= 0) {
return
}
etOnScrubStart()
let etCount = CGFloat(max(1, etTitleKeys.count))
let etNewProgress = min(etCount - 0.001, max(0, etX / etWidth * etCount))
etProgress = etNewProgress
let etFrame = Int(etNewProgress)
if (etFrame != etLastFrame) {
etLastFrame = etFrame
ETHaptics.etTick()
}
}
}
