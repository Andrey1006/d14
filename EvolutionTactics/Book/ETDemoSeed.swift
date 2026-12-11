import Foundation

struct ETDemoSeed {
static let etSquadNameKey = "demo.squad.name"
static let etKitIndex = 0
static let etLevel = ETLevel.etSundayCoach
static let etStyleTag = ETTag.etControl
static let etStartEra = ETEra.etPioneers

static func etDaysAgo(etDays: Int, etHour: Int, etNow: Date) -> Date {
let etCalendar = Calendar.current
let etDay = etCalendar.date(byAdding: .day, value: -etDays, to: etCalendar.startOfDay(for: etNow)) ?? etNow
return etCalendar.date(byAdding: .hour, value: etHour, to: etDay) ?? etDay
}

static func etStudies(etNow: Date) -> [ETStudyRecord] {
return [
ETStudyRecord(id: "demo.study.pyramid", etSchemeId: "pyramid", etDate: etDaysAgo(etDays: 5, etHour: 20, etNow: etNow)),
ETStudyRecord(id: "demo.study.wm", etSchemeId: "wm", etDate: etDaysAgo(etDays: 4, etHour: 21, etNow: etNow)),
ETStudyRecord(id: "demo.study.sweeper", etSchemeId: "sweeper", etDate: etDaysAgo(etDays: 2, etHour: 19, etNow: etNow)),
ETStudyRecord(id: "demo.study.doublepivot", etSchemeId: "doublepivot", etDate: etDaysAgo(etDays: 1, etHour: 22, etNow: etNow))
]
}

static func etDrills(etNow: Date) -> [ETDrillAttempt] {
return [
ETDrillAttempt(id: "demo.drill.pyramid", etSchemeId: "pyramid", etDate: etDaysAgo(etDays: 5, etHour: 20, etNow: etNow), etBroken: true, etSeconds: 23, etMisses: 1),
ETDrillAttempt(id: "demo.drill.wm", etSchemeId: "wm", etDate: etDaysAgo(etDays: 4, etHour: 21, etNow: etNow), etBroken: true, etSeconds: 41, etMisses: 2),
ETDrillAttempt(id: "demo.drill.sweeper", etSchemeId: "sweeper", etDate: etDaysAgo(etDays: 2, etHour: 19, etNow: etNow), etBroken: false, etSeconds: 66, etMisses: 4)
]
}

static func etClashes(etNow: Date) -> [ETClashRecord] {
let etHome = ETSchemeLibrary.etScheme(etId: "totalrotation")
let etAway = ETSchemeLibrary.etScheme(etId: "twinbanks")
if let etHome = etHome, let etAway = etAway {
let etResult = ETPitchReading.etReadClash(etHome: etHome, etAway: etAway)
return [
ETClashRecord(id: "demo.clash.rotation.banks", etHomeId: etHome.id, etAwayId: etAway.id, etDate: etDaysAgo(etDays: 1, etHour: 22, etNow: etNow), etHomeZones: etResult.etHomeZonesWon, etAwayZones: etResult.etAwayZonesWon)
]
}
return []
}
}
