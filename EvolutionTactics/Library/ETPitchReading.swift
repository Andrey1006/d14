import SwiftUI

struct ETBreakReading {
let etOnside: Bool
let etPastLine: Bool
let etInSpace: Bool
let etLaneOpen: Bool
let etNearestMeters: CGFloat

var etIsBroken: Bool {
return etOnside && etPastLine && etInSpace && etLaneOpen
}
}

struct ETOverload {
let etFrame: Int
let etZone: Int
let etHomeCount: Int
let etAwayCount: Int
}

struct ETClashResult {
let etHomeFrames: [[CGPoint]]
let etAwayFrames: [[CGPoint]]
let etBalls: [CGPoint]
let etHomeZonesWon: Int
let etAwayZonesWon: Int
let etHomeBest: ETOverload?
let etAwayBest: ETOverload?
}

struct ETPitchReading {
static let etMetersPerX: CGFloat = 0.68
static let etMetersPerY: CGFloat = 1.05
static let etFreeRadius: CGFloat = 8
static let etLaneWidth: CGFloat = 3.5
static let etHoldShare: CGFloat = 0.32
static let etGapGridStep = 2
static var etGapCache: [String : Double] = [:]

static func etMeters(etFrom: CGPoint, etTo: CGPoint) -> CGFloat {
let etDX = (etFrom.x - etTo.x) * etMetersPerX
let etDY = (etFrom.y - etTo.y) * etMetersPerY
return sqrt(etDX * etDX + etDY * etDY)
}

static func etLaneGap(etPoint: CGPoint, etFrom: CGPoint, etTo: CGPoint) -> CGFloat {
let etAX = etFrom.x * etMetersPerX
let etAY = etFrom.y * etMetersPerY
let etBX = etTo.x * etMetersPerX
let etBY = etTo.y * etMetersPerY
let etPX = etPoint.x * etMetersPerX
let etPY = etPoint.y * etMetersPerY
let etDX = etBX - etAX
let etDY = etBY - etAY
let etLength = etDX * etDX + etDY * etDY
var etShare: CGFloat = 0
if (etLength > 0) {
etShare = ((etPX - etAX) * etDX + (etPY - etAY) * etDY) / etLength
etShare = min(1, max(0, etShare))
}
let etQX = etAX + etShare * etDX
let etQY = etAY + etShare * etDY
return sqrt((etPX - etQX) * (etPX - etQX) + (etPY - etQY) * (etPY - etQY))
}

static func etSmooth(etValue: CGFloat) -> CGFloat {
let etClamped = min(1, max(0, etValue))
return etClamped * etClamped * (3 - 2 * etClamped)
}

static func etBlend(etFrom: [CGPoint], etTo: [CGPoint], etAmount: CGFloat) -> [CGPoint] {
if (etFrom.count != etTo.count) {
return etTo
}
return etFrom.indices.map { etIndex in
etBlendPoint(etFrom: etFrom[etIndex], etTo: etTo[etIndex], etAmount: etAmount)
}
}

static func etBlendPoint(etFrom: CGPoint, etTo: CGPoint, etAmount: CGFloat) -> CGPoint {
return CGPoint(x: etFrom.x + (etTo.x - etFrom.x) * etAmount, y: etFrom.y + (etTo.y - etFrom.y) * etAmount)
}

static func etSegment(etProgress: CGFloat, etCount: Int) -> (etFrom: Int, etTo: Int, etAmount: CGFloat) {
if (etCount <= 1) {
return (0, 0, 0)
}
let etTotal = CGFloat(etCount)
var etWrapped = etProgress.truncatingRemainder(dividingBy: etTotal)
if (etWrapped < 0) {
etWrapped += etTotal
}
let etFrom = min(etCount - 1, Int(etWrapped))
let etTo = (etFrom + 1) % etCount
let etLocal = etWrapped - CGFloat(etFrom)
let etMoving = (etLocal - etHoldShare) / (1 - etHoldShare)
return (etFrom, etTo, etSmooth(etValue: etMoving))
}

static func etFlip(etPoint: CGPoint) -> CGPoint {
return CGPoint(x: 100 - etPoint.x, y: 100 - etPoint.y)
}

static func etFlipAll(etPoints: [CGPoint]) -> [CGPoint] {
return etPoints.map { etPoint in
etFlip(etPoint: etPoint)
}
}

static func etZone(etPoint: CGPoint) -> Int {
let etColumn = min(2, max(0, Int(etPoint.x / 33.34)))
let etRow = min(2, max(0, Int(etPoint.y / 33.34)))
return etRow * 3 + etColumn
}

static func etZoneCounts(etPoints: [CGPoint]) -> [Int] {
let etOutfield = etPoints.dropFirst()
return (0..<9).map { etZoneIndex in
etOutfield.filter { etPoint in
etZone(etPoint: etPoint) == etZoneIndex
}.count
}
}

static func etReadBreak(etScheme: ETScheme, etSpot: CGPoint) -> ETBreakReading {
let etDefenders = etScheme.etFrame(etIndex: ETFrame.etCrack)
let etCarrier = etScheme.etRivalCarrierSpot
let etDepths = etDefenders.map { etPoint in
etPoint.y
}.sorted(by: >)
var etSecondLast: CGFloat = 100
if (etDepths.count >= 2) {
etSecondLast = etDepths[1]
}
let etOnside = etSpot.y <= max(etSecondLast, etCarrier.y)
let etPastLine = etSpot.y >= etScheme.etLineY
let etNearest = etDefenders.map { etPoint in
etMeters(etFrom: etPoint, etTo: etSpot)
}.min() ?? 100
let etTightestLane = etDefenders.map { etPoint in
etLaneGap(etPoint: etPoint, etFrom: etCarrier, etTo: etSpot)
}.min() ?? 100
return ETBreakReading(etOnside: etOnside, etPastLine: etPastLine, etInSpace: etNearest >= etFreeRadius, etLaneOpen: etTightestLane >= etLaneWidth, etNearestMeters: etNearest)
}

static func etGapShare(etScheme: ETScheme) -> Double {
if let etCached = etGapCache[etScheme.id] {
return etCached
}
let etSteps = Array(stride(from: 2, through: 98, by: etGapGridStep))
let etSpots = etSteps.flatMap { etX in
etSteps.map { etY in
CGPoint(x: etX, y: etY)
}
}
let etReadings = etSpots.map { etSpot in
etReadBreak(etScheme: etScheme, etSpot: etSpot)
}
let etReachable = etReadings.filter { etReading in
etReading.etOnside && etReading.etPastLine
}
let etBroken = etReachable.filter { etReading in
etReading.etIsBroken
}
var etShare: Double = 0
if (etReachable.isEmpty == false) {
etShare = Double(etBroken.count) / Double(etReachable.count)
}
etGapCache[etScheme.id] = etShare
return etShare
}

static func etReadClash(etHome: ETScheme, etAway: ETScheme) -> ETClashResult {
let etHomeFrames = [
etHome.etFrame(etIndex: ETFrame.etShape),
etHome.etFrame(etIndex: ETFrame.etAttack),
etHome.etFrame(etIndex: ETFrame.etDefend)
]
let etAwayFrames = [
etFlipAll(etPoints: etAway.etFrame(etIndex: ETFrame.etShape)),
etFlipAll(etPoints: etAway.etFrame(etIndex: ETFrame.etDefend)),
etFlipAll(etPoints: etAway.etFrame(etIndex: ETFrame.etAttack))
]
let etBalls = [
CGPoint(x: 50, y: 50),
etHome.etBall(etIndex: ETFrame.etAttack),
etFlip(etPoint: etAway.etBall(etIndex: ETFrame.etAttack))
]
let etOverloads = etHomeFrames.indices.flatMap { etFrameIndex in
etFrameOverloads(etFrameIndex: etFrameIndex, etHomeZones: etZoneCounts(etPoints: etHomeFrames[etFrameIndex]), etAwayZones: etZoneCounts(etPoints: etAwayFrames[etFrameIndex]))
}
let etHomeWins = etOverloads.filter { etOverload in
etOverload.etHomeCount > etOverload.etAwayCount
}
let etAwayWins = etOverloads.filter { etOverload in
etOverload.etAwayCount > etOverload.etHomeCount
}
let etHomeBest = etHomeWins.max { etLeft, etRight in
etLeft.etHomeCount - etLeft.etAwayCount < etRight.etHomeCount - etRight.etAwayCount
}
let etAwayBest = etAwayWins.max { etLeft, etRight in
etLeft.etAwayCount - etLeft.etHomeCount < etRight.etAwayCount - etRight.etHomeCount
}
return ETClashResult(etHomeFrames: etHomeFrames, etAwayFrames: etAwayFrames, etBalls: etBalls, etHomeZonesWon: etHomeWins.count, etAwayZonesWon: etAwayWins.count, etHomeBest: etHomeBest, etAwayBest: etAwayBest)
}

static func etFrameOverloads(etFrameIndex: Int, etHomeZones: [Int], etAwayZones: [Int]) -> [ETOverload] {
return etHomeZones.indices.map { etZoneIndex in
ETOverload(etFrame: etFrameIndex, etZone: etZoneIndex, etHomeCount: etHomeZones[etZoneIndex], etAwayCount: etAwayZones[etZoneIndex])
}
}
}
