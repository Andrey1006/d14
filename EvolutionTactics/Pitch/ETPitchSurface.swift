import SwiftUI

struct ETPitchSurface: View {
static let etAspect: CGFloat = 68.0 / 105.0
static let etStripeCount = 10

var body: some View {
Canvas { etContext, etSize in
etDrawGrass(etContext: etContext, etSize: etSize)
etDrawLines(etContext: etContext, etSize: etSize)
}
}

func etDrawGrass(etContext: GraphicsContext, etSize: CGSize) {
etContext.fill(Path(CGRect(origin: .zero, size: etSize)), with: .color(ETColor.etGrass))
let etStripeHeight = etSize.height / CGFloat(ETPitchSurface.etStripeCount)
let etEvenStripes = stride(from: 0, to: ETPitchSurface.etStripeCount, by: 2)
etEvenStripes.forEach { etIndex in
let etRect = CGRect(x: 0, y: CGFloat(etIndex) * etStripeHeight, width: etSize.width, height: etStripeHeight)
etContext.fill(Path(etRect), with: .color(ETColor.etGrassStripe))
}
}

func etDrawLines(etContext: GraphicsContext, etSize: CGSize) {
let etWidth = etSize.width
let etHeight = etSize.height
let etInset: CGFloat = 6
var etPath = Path()
etPath.addRect(CGRect(x: etInset, y: etInset, width: etWidth - etInset * 2, height: etHeight - etInset * 2))
etPath.move(to: CGPoint(x: etInset, y: etHeight / 2))
etPath.addLine(to: CGPoint(x: etWidth - etInset, y: etHeight / 2))
let etCircleRadius = etWidth * 0.135
etPath.addEllipse(in: CGRect(x: etWidth / 2 - etCircleRadius, y: etHeight / 2 - etCircleRadius, width: etCircleRadius * 2, height: etCircleRadius * 2))
let etBoxWidth = etWidth * 0.59
let etBoxDepth = etHeight * 0.157
let etSmallWidth = etWidth * 0.27
let etSmallDepth = etHeight * 0.052
etPath.addRect(CGRect(x: (etWidth - etBoxWidth) / 2, y: etInset, width: etBoxWidth, height: etBoxDepth))
etPath.addRect(CGRect(x: (etWidth - etBoxWidth) / 2, y: etHeight - etInset - etBoxDepth, width: etBoxWidth, height: etBoxDepth))
etPath.addRect(CGRect(x: (etWidth - etSmallWidth) / 2, y: etInset, width: etSmallWidth, height: etSmallDepth))
etPath.addRect(CGRect(x: (etWidth - etSmallWidth) / 2, y: etHeight - etInset - etSmallDepth, width: etSmallWidth, height: etSmallDepth))
etContext.stroke(etPath, with: .color(ETColor.etChalk), lineWidth: 1.2)
let etSpot: CGFloat = 3
etContext.fill(Path(ellipseIn: CGRect(x: etWidth / 2 - etSpot / 2, y: etHeight / 2 - etSpot / 2, width: etSpot, height: etSpot)), with: .color(ETColor.etChalk))
let etGoalWidth = etWidth * 0.11
var etGoals = Path()
etGoals.addRect(CGRect(x: (etWidth - etGoalWidth) / 2, y: etInset - 4, width: etGoalWidth, height: 4))
etGoals.addRect(CGRect(x: (etWidth - etGoalWidth) / 2, y: etHeight - etInset, width: etGoalWidth, height: 4))
etContext.stroke(etGoals, with: .color(ETColor.etText), lineWidth: 1.5)
}

static func etPlace(etPoint: CGPoint, etSize: CGSize) -> CGPoint {
return CGPoint(x: etPoint.x / 100 * etSize.width, y: etPoint.y / 100 * etSize.height)
}

static func etUnplace(etLocation: CGPoint, etSize: CGSize) -> CGPoint {
if (etSize.width <= 0 || etSize.height <= 0) {
return CGPoint(x: 50, y: 50)
}
let etX = min(98, max(2, etLocation.x / etSize.width * 100))
let etY = min(98, max(2, etLocation.y / etSize.height * 100))
return CGPoint(x: etX, y: etY)
}
}
