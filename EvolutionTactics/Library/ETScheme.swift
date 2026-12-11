import SwiftUI

struct ETTag {
static let etAttack = 0
static let etControl = 1
static let etWall = 2
static let etAll = [0, 1, 2]

static func etTitleKey(etTag: Int) -> String {
return "tag.\(etTag).title"
}

static func etEmojiKey(etTag: Int) -> String {
return "tag.\(etTag).emoji"
}

static func etBlurbKey(etTag: Int) -> String {
return "tag.\(etTag).blurb"
}
}

struct ETEra {
static let etPioneers = 0
static let etClassics = 1
static let etSystems = 2
static let etModern = 3
static let etAll = [0, 1, 2, 3]

static func etTitleKey(etEra: Int) -> String {
return "era.\(etEra).title"
}

static func etSpanKey(etEra: Int) -> String {
return "era.\(etEra).span"
}

static func etBlurbKey(etEra: Int) -> String {
return "era.\(etEra).blurb"
}

static func etEmojiKey(etEra: Int) -> String {
return "era.emoji.\(etEra)"
}

static func etArtName(etEra: Int) -> String {
let etNames = ["era_pioneers", "era_classics", "era_systems", "era_modern"]
if (etEra >= 0 && etEra < etNames.count) {
return etNames[etEra]
}
return etNames[0]
}
}

struct ETFrame {
static let etShape = 0
static let etAttack = 1
static let etDefend = 2
static let etCrack = 3
static let etBreak = 4
static let etCount = 5

static func etTitleKey(etFrame: Int) -> String {
return "frame.\(etFrame).title"
}

static func etAllTitleKeys() -> [String] {
return (0..<etCount).map { etFrame in
etTitleKey(etFrame: etFrame)
}
}
}

struct ETScheme: Identifiable {
let id: String
let etYear: Int
let etEra: Int
let etTag: Int
let etShape: String
let etLines: [Int]
let etBrokenById: String
let etFrames: [[CGPoint]]
let etRivalSetup: [CGPoint]
let etRivalBreak: [CGPoint]
let etBalls: [CGPoint]
let etBreakerIndex: Int
let etCarrierIndex: Int
let etLineY: CGFloat
let etHint: CGRect

init(etRecord: [String : Any]) {
id = etRecord["id"] as? String ?? "unknown"
etYear = (etRecord["year"] as? NSNumber)?.intValue ?? 1900
etEra = (etRecord["era"] as? NSNumber)?.intValue ?? 0
etTag = (etRecord["tag"] as? NSNumber)?.intValue ?? 0
etShape = etRecord["shape"] as? String ?? ""
etLines = ETScheme.etNumbers(etText: etRecord["lines"] as? String ?? "").map { etValue in
Int(etValue)
}
etBrokenById = etRecord["broken"] as? String ?? ""
let etFrameTexts = etRecord["frames"] as? [String] ?? []
etFrames = etFrameTexts.map { etText in
ETScheme.etSpots(etText: etText)
}
etRivalSetup = ETScheme.etSpots(etText: etRecord["rivalSetup"] as? String ?? "")
etRivalBreak = ETScheme.etSpots(etText: etRecord["rivalBreak"] as? String ?? "")
etBalls = ETScheme.etSpots(etText: etRecord["balls"] as? String ?? "")
etBreakerIndex = (etRecord["breaker"] as? NSNumber)?.intValue ?? 10
etCarrierIndex = (etRecord["carrier"] as? NSNumber)?.intValue ?? 0
etLineY = CGFloat((etRecord["line"] as? NSNumber)?.doubleValue ?? 60)
let etHintNumbers = ETScheme.etNumbers(etText: etRecord["hint"] as? String ?? "")
if (etHintNumbers.count == 4) {
etHint = CGRect(x: etHintNumbers[0], y: etHintNumbers[1], width: etHintNumbers[2] - etHintNumbers[0], height: etHintNumbers[3] - etHintNumbers[1])
} else {
etHint = CGRect.zero
}
}

static func etSpots(etText: String) -> [CGPoint] {
let etPairs = etText.split(separator: " ")
return etPairs.compactMap { etPair in
let etParts = etPair.split(separator: ",")
if (etParts.count != 2) {
return nil
}
if let etX = Double(etParts[0]), let etY = Double(etParts[1]) {
return CGPoint(x: etX, y: etY)
}
return nil
}
}

static func etNumbers(etText: String) -> [Double] {
let etParts = etText.split { etCharacter in
etCharacter == " " || etCharacter == ","
}
return etParts.compactMap { etPart in
Double(etPart)
}
}

var etNameKey: String {
return "scheme.\(id).name"
}

var etStoryKey: String {
return "scheme.\(id).story"
}

var etStrengthKey: String {
return "scheme.\(id).strength"
}

var etWeaknessKey: String {
return "scheme.\(id).weakness"
}

var etDrillKey: String {
return "scheme.\(id).drill"
}

func etNoteKey(etFrame: Int) -> String {
if (etFrame <= 0) {
return etStoryKey
}
return "scheme.\(id).note\(etFrame)"
}

func etFrame(etIndex: Int) -> [CGPoint] {
if (etIndex >= 0 && etIndex < etFrames.count) {
return etFrames[etIndex]
}
return etFrames.first ?? []
}

func etBall(etIndex: Int) -> CGPoint {
if (etIndex == ETFrame.etCrack) {
return etRivalCarrierSpot
}
if (etIndex == ETFrame.etBreak && etBreakerIndex >= 0 && etBreakerIndex < etRivalBreak.count) {
return etRivalBreak[etBreakerIndex]
}
if (etIndex >= 0 && etIndex < etBalls.count) {
return etBalls[etIndex]
}
return CGPoint(x: 50, y: 50)
}

var etRivalCarrierSpot: CGPoint {
if (etCarrierIndex >= 0 && etCarrierIndex < etRivalSetup.count) {
return etRivalSetup[etCarrierIndex]
}
return CGPoint(x: 50, y: 40)
}

var etRivalBreakerSpot: CGPoint {
if (etBreakerIndex >= 0 && etBreakerIndex < etRivalSetup.count) {
return etRivalSetup[etBreakerIndex]
}
return CGPoint(x: 50, y: 50)
}
}
