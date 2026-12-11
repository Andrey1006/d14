import SwiftUI

struct ETPlayersLayer: View {
let etPoints: [CGPoint]
let etColor: Color
let etSize: CGSize
var etOpacity: Double = 1
var etHollow: Bool = false
var etMarkerSize: CGFloat = 20
var etSkipIndex = -1

var body: some View {
ZStack {
ForEach(etPoints.indices, id: \.self) { etIndex in
ETPlayerMark(etNumber: etIndex + 1, etColor: etColor, etHollow: etHollow, etMarkerSize: etMarkerSize)
.position(ETPitchSurface.etPlace(etPoint: etPoints[etIndex], etSize: etSize))
.opacity(etIndex == etSkipIndex ? 0 : 1)
}
}
.opacity(etOpacity)
.allowsHitTesting(false)
}
}

struct ETPlayerMark: View {
let etNumber: Int
let etColor: Color
var etHollow: Bool = false
var etMarkerSize: CGFloat = 20

var body: some View {
ZStack {
Circle()
.fill(etHollow ? ETColor.etNight : etColor)
Circle()
.stroke(etColor, lineWidth: 2)
Text("\(etNumber)")
.font(ETFont.etNumber(etSize: etMarkerSize * 0.55))
.foregroundColor(etHollow ? etColor : ETColor.etInk)
}
.frame(width: etMarkerSize, height: etMarkerSize)
.shadow(color: etColor.opacity(0.6), radius: ETDepth.etPlayerShadowRadius, x: 0, y: 0)
}
}

struct ETBallMark: View {
let etPoint: CGPoint
let etSize: CGSize

var body: some View {
Circle()
.fill(ETColor.etBall)
.frame(width: 9, height: 9)
.shadow(color: ETColor.etBall.opacity(0.8), radius: 5, x: 0, y: 0)
.position(ETPitchSurface.etPlace(etPoint: etPoint, etSize: etSize))
.allowsHitTesting(false)
}
}

struct ETRunArrows: View {
static let etMinimumRun: CGFloat = 5

let etFrom: [CGPoint]
let etTo: [CGPoint]
let etColor: Color
let etSize: CGSize
var etOpacity: Double = 1

var body: some View {
Canvas { etContext, etCanvasSize in
etDrawRuns(etContext: etContext)
}
.opacity(etOpacity)
.allowsHitTesting(false)
}

func etDrawRuns(etContext: GraphicsContext) {
if (etFrom.count != etTo.count) {
return
}
etFrom.indices.forEach { etIndex in
let etStart = etFrom[etIndex]
let etEnd = etTo[etIndex]
let etLength = hypot(etEnd.x - etStart.x, etEnd.y - etStart.y)
if (etLength >= ETRunArrows.etMinimumRun) {
etDrawArrow(etContext: etContext, etStart: ETPitchSurface.etPlace(etPoint: etStart, etSize: etSize), etEnd: ETPitchSurface.etPlace(etPoint: etEnd, etSize: etSize))
}
}
}

func etDrawArrow(etContext: GraphicsContext, etStart: CGPoint, etEnd: CGPoint) {
var etLine = Path()
etLine.move(to: etStart)
etLine.addLine(to: etEnd)
etContext.stroke(etLine, with: .color(etColor.opacity(0.7)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [4, 4]))
let etAngle = atan2(etEnd.y - etStart.y, etEnd.x - etStart.x)
let etHead: CGFloat = 7
var etTip = Path()
etTip.move(to: etEnd)
etTip.addLine(to: CGPoint(x: etEnd.x - etHead * cos(etAngle - 0.45), y: etEnd.y - etHead * sin(etAngle - 0.45)))
etTip.move(to: etEnd)
etTip.addLine(to: CGPoint(x: etEnd.x - etHead * cos(etAngle + 0.45), y: etEnd.y - etHead * sin(etAngle + 0.45)))
etContext.stroke(etTip, with: .color(etColor), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
}
}

struct ETZoneLayer: View {
let etHomeZones: [Int]
let etAwayZones: [Int]
let etHomeColor: Color
let etAwayColor: Color

var body: some View {
VStack(spacing: 0) {
ForEach(0..<3, id: \.self) { etRow in
HStack(spacing: 0) {
ForEach(0..<3, id: \.self) { etColumn in
etZoneCell(etZoneIndex: etRow * 3 + etColumn)
}
}
}
}
.allowsHitTesting(false)
}

func etZoneCell(etZoneIndex: Int) -> some View {
var etHome = 0
if (etZoneIndex < etHomeZones.count) {
etHome = etHomeZones[etZoneIndex]
}
var etAway = 0
if (etZoneIndex < etAwayZones.count) {
etAway = etAwayZones[etZoneIndex]
}
let etDifference = etHome - etAway
var etTint = etAwayColor
if (etDifference > 0) {
etTint = etHomeColor
}
let etStrength = min(0.34, Double(abs(etDifference)) * 0.11)
return ZStack(alignment: .topLeading) {
Rectangle()
.fill(etTint.opacity(etDifference == 0 ? 0 : etStrength))
Rectangle()
.stroke(ETColor.etChalkFaint, style: StrokeStyle(lineWidth: 1, dash: [3, 5]))
Text("\(etHome)·\(etAway)")
.font(ETFont.etNumber(etSize: 11))
.foregroundColor(etDifference == 0 ? ETColor.etTextFaint : etTint)
.padding(4)
}
.frame(maxWidth: .infinity, maxHeight: .infinity)
}
}

struct ETLineToBreak: View {
let etLineY: CGFloat
let etSize: CGSize
let etColor: Color

var body: some View {
Path { etPath in
let etY = etLineY / 100 * etSize.height
etPath.move(to: CGPoint(x: 0, y: etY))
etPath.addLine(to: CGPoint(x: etSize.width, y: etY))
}
.stroke(etColor, style: StrokeStyle(lineWidth: 1.5, dash: [8, 6]))
.allowsHitTesting(false)
}
}

struct ETHintZone: View {
let etRect: CGRect
let etSize: CGSize

var body: some View {
let etOrigin = ETPitchSurface.etPlace(etPoint: etRect.origin, etSize: etSize)
let etWidth = etRect.width / 100 * etSize.width
let etHeight = etRect.height / 100 * etSize.height
return Rectangle()
.fill(ETColor.etHintZone)
.overlay(ETBracketFrame(etArm: 8).stroke(ETColor.etHintStroke, lineWidth: 2))
.frame(width: etWidth, height: etHeight)
.position(x: etOrigin.x + etWidth / 2, y: etOrigin.y + etHeight / 2)
.allowsHitTesting(false)
}
}
