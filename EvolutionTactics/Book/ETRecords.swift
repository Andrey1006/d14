import Foundation

struct ETLevel {
static let etNovice = 0
static let etSundayCoach = 1
static let etAnalyst = 2
static let etAll = [0, 1, 2]

static func etTitleKey(etLevel: Int) -> String {
return "level.\(etLevel).title"
}

static func etBlurbKey(etLevel: Int) -> String {
return "level.\(etLevel).blurb"
}

static func etEmojiKey(etLevel: Int) -> String {
return "level.\(etLevel).emoji"
}
}

struct ETTempo {
static let etSlow = 0
static let etMatch = 1
static let etFast = 2
static let etAll = [0, 1, 2]
static let etSecondsPerFrame: [Double] = [3.4, 2.4, 1.5]

static func etSeconds(etTempo: Int) -> Double {
if (etTempo >= 0 && etTempo < etSecondsPerFrame.count) {
return etSecondsPerFrame[etTempo]
}
return etSecondsPerFrame[1]
}

static func etTitleKey(etTempo: Int) -> String {
return "tempo.\(etTempo).title"
}
}

struct ETProfile {
var etSquadName: String
var etKitIndex: Int
var etLevel: Int
var etStyleTag: Int
var etStartEra: Int
var etJoinedAt: Date

init(etSquadName: String, etKitIndex: Int, etLevel: Int, etStyleTag: Int, etStartEra: Int, etJoinedAt: Date) {
self.etSquadName = etSquadName
self.etKitIndex = etKitIndex
self.etLevel = etLevel
self.etStyleTag = etStyleTag
self.etStartEra = etStartEra
self.etJoinedAt = etJoinedAt
}

init?(etDictionary: [String : Any]) {
if let etName = etDictionary["squad"] as? String {
etSquadName = etName
} else {
return nil
}
etKitIndex = (etDictionary["kit"] as? NSNumber)?.intValue ?? 0
etLevel = (etDictionary["level"] as? NSNumber)?.intValue ?? ETLevel.etSundayCoach
etStyleTag = (etDictionary["style"] as? NSNumber)?.intValue ?? ETTag.etControl
etStartEra = (etDictionary["era"] as? NSNumber)?.intValue ?? ETEra.etPioneers
let etJoined = (etDictionary["joined"] as? NSNumber)?.doubleValue ?? Date().timeIntervalSince1970
etJoinedAt = Date(timeIntervalSince1970: etJoined)
}

func etDictionary() -> [String : Any] {
return [
"squad" : etSquadName,
"kit" : etKitIndex,
"level" : etLevel,
"style" : etStyleTag,
"era" : etStartEra,
"joined" : etJoinedAt.timeIntervalSince1970
]
}
}

struct ETStudyRecord: Identifiable, Hashable {
let id: String
let etSchemeId: String
let etDate: Date

init(id: String, etSchemeId: String, etDate: Date) {
self.id = id
self.etSchemeId = etSchemeId
self.etDate = etDate
}

init?(etDictionary: [String : Any]) {
if let etStoredId = etDictionary["id"] as? String, let etScheme = etDictionary["scheme"] as? String {
id = etStoredId
etSchemeId = etScheme
} else {
return nil
}
etDate = Date(timeIntervalSince1970: (etDictionary["date"] as? NSNumber)?.doubleValue ?? 0)
}

func etDictionary() -> [String : Any] {
return [
"id" : id,
"scheme" : etSchemeId,
"date" : etDate.timeIntervalSince1970
]
}
}

struct ETDrillAttempt: Identifiable, Hashable {
let id: String
let etSchemeId: String
let etDate: Date
let etBroken: Bool
let etSeconds: Int
let etMisses: Int

init(id: String, etSchemeId: String, etDate: Date, etBroken: Bool, etSeconds: Int, etMisses: Int) {
self.id = id
self.etSchemeId = etSchemeId
self.etDate = etDate
self.etBroken = etBroken
self.etSeconds = etSeconds
self.etMisses = etMisses
}

init?(etDictionary: [String : Any]) {
if let etStoredId = etDictionary["id"] as? String, let etScheme = etDictionary["scheme"] as? String {
id = etStoredId
etSchemeId = etScheme
} else {
return nil
}
etDate = Date(timeIntervalSince1970: (etDictionary["date"] as? NSNumber)?.doubleValue ?? 0)
etBroken = (etDictionary["broken"] as? NSNumber)?.boolValue ?? false
etSeconds = (etDictionary["seconds"] as? NSNumber)?.intValue ?? 0
etMisses = (etDictionary["misses"] as? NSNumber)?.intValue ?? 0
}

func etDictionary() -> [String : Any] {
return [
"id" : id,
"scheme" : etSchemeId,
"date" : etDate.timeIntervalSince1970,
"broken" : etBroken,
"seconds" : etSeconds,
"misses" : etMisses
]
}
}

struct ETClashRecord: Identifiable, Hashable {
let id: String
let etHomeId: String
let etAwayId: String
let etDate: Date
let etHomeZones: Int
let etAwayZones: Int

init(id: String, etHomeId: String, etAwayId: String, etDate: Date, etHomeZones: Int, etAwayZones: Int) {
self.id = id
self.etHomeId = etHomeId
self.etAwayId = etAwayId
self.etDate = etDate
self.etHomeZones = etHomeZones
self.etAwayZones = etAwayZones
}

init?(etDictionary: [String : Any]) {
if let etStoredId = etDictionary["id"] as? String, let etHome = etDictionary["home"] as? String, let etAway = etDictionary["away"] as? String {
id = etStoredId
etHomeId = etHome
etAwayId = etAway
} else {
return nil
}
etDate = Date(timeIntervalSince1970: (etDictionary["date"] as? NSNumber)?.doubleValue ?? 0)
etHomeZones = (etDictionary["homeZones"] as? NSNumber)?.intValue ?? 0
etAwayZones = (etDictionary["awayZones"] as? NSNumber)?.intValue ?? 0
}

func etDictionary() -> [String : Any] {
return [
"id" : id,
"home" : etHomeId,
"away" : etAwayId,
"date" : etDate.timeIntervalSince1970,
"homeZones" : etHomeZones,
"awayZones" : etAwayZones
]
}
}
