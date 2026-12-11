import Foundation
import Combine
import SwiftUI

class ETStore: ObservableObject {
static let etProfileKey = "et.book.profile"
static let etStudiesKey = "et.book.studies"
static let etDrillsKey = "et.book.drills"
static let etClashesKey = "et.book.clashes"
static let etTempoKey = "et.settings.tempo"
static let etOverloadKey = "et.settings.overload"
static let etFormatKey = "et.book.format"
static let etDemoKey = "et.book.demoseeded"
static let etFormatVersion = 1
static let etActivityWindowDays = 14

@Published var etProfile: ETProfile?
@Published var etStudies: [ETStudyRecord] = []
@Published var etDrills: [ETDrillAttempt] = []
@Published var etClashes: [ETClashRecord] = []
@Published var etHapticsOn: Bool = true {
didSet {
UserDefaults.standard.set(etHapticsOn, forKey: ETHaptics.etEnabledKey)
}
}
@Published var etTempo: Int = ETTempo.etMatch {
didSet {
UserDefaults.standard.set(etTempo, forKey: ETStore.etTempoKey)
}
}
@Published var etShowOverload: Bool = true {
didSet {
UserDefaults.standard.set(etShowOverload, forKey: ETStore.etOverloadKey)
}
}

init() {
etLoad()
}

func etLoad() {
let etDefaults = UserDefaults.standard
let etStoredFormat = etDefaults.integer(forKey: ETStore.etFormatKey)
if (etStoredFormat > ETStore.etFormatVersion) {
etDefaults.removeObject(forKey: ETStore.etStudiesKey)
etDefaults.removeObject(forKey: ETStore.etDrillsKey)
etDefaults.removeObject(forKey: ETStore.etClashesKey)
}
etDefaults.set(ETStore.etFormatVersion, forKey: ETStore.etFormatKey)
if let etProfileDictionary = etDefaults.dictionary(forKey: ETStore.etProfileKey) {
etProfile = ETProfile(etDictionary: etProfileDictionary)
}
let etStudyDictionaries = etDefaults.array(forKey: ETStore.etStudiesKey) as? [[String : Any]] ?? []
etStudies = etStudyDictionaries.compactMap { etDictionary in
ETStudyRecord(etDictionary: etDictionary)
}
let etDrillDictionaries = etDefaults.array(forKey: ETStore.etDrillsKey) as? [[String : Any]] ?? []
etDrills = etDrillDictionaries.compactMap { etDictionary in
ETDrillAttempt(etDictionary: etDictionary)
}
let etClashDictionaries = etDefaults.array(forKey: ETStore.etClashesKey) as? [[String : Any]] ?? []
etClashes = etClashDictionaries.compactMap { etDictionary in
ETClashRecord(etDictionary: etDictionary)
}
etHapticsOn = ETHaptics.etIsOn()
if (etDefaults.object(forKey: ETStore.etTempoKey) != nil) {
etTempo = etDefaults.integer(forKey: ETStore.etTempoKey)
}
if (etDefaults.object(forKey: ETStore.etOverloadKey) != nil) {
etShowOverload = etDefaults.bool(forKey: ETStore.etOverloadKey)
}
}

func etSaveHistory() {
let etDefaults = UserDefaults.standard
let etStudyList = etStudies.map { etRecord in
etRecord.etDictionary()
}
let etDrillList = etDrills.map { etRecord in
etRecord.etDictionary()
}
let etClashList = etClashes.map { etRecord in
etRecord.etDictionary()
}
etDefaults.set(etStudyList, forKey: ETStore.etStudiesKey)
etDefaults.set(etDrillList, forKey: ETStore.etDrillsKey)
etDefaults.set(etClashList, forKey: ETStore.etClashesKey)
}

func etJoin(etNewProfile: ETProfile) {
etProfile = etNewProfile
UserDefaults.standard.set(etNewProfile.etDictionary(), forKey: ETStore.etProfileKey)
etTempo = ETTempo.etAll[min(etNewProfile.etLevel, ETTempo.etAll.count - 1)]
if (UserDefaults.standard.bool(forKey: ETStore.etDemoKey) == false) {
etStudies = ETDemoSeed.etStudies(etNow: Date())
etDrills = ETDemoSeed.etDrills(etNow: Date())
etClashes = ETDemoSeed.etClashes(etNow: Date())
UserDefaults.standard.set(true, forKey: ETStore.etDemoKey)
etSaveHistory()
}
}

func etUpdateProfile(etNewProfile: ETProfile) {
etProfile = etNewProfile
UserDefaults.standard.set(etNewProfile.etDictionary(), forKey: ETStore.etProfileKey)
}

func etRecordStudy(etSchemeId: String) {
let etToday = Calendar.current.startOfDay(for: Date())
let etAlreadyToday = etStudies.contains { etRecord in
etRecord.etSchemeId == etSchemeId && Calendar.current.startOfDay(for: etRecord.etDate) == etToday
}
if (etAlreadyToday == true) {
return
}
etStudies.append(ETStudyRecord(id: UUID().uuidString, etSchemeId: etSchemeId, etDate: Date()))
etSaveHistory()
}

func etRecordDrill(etSchemeId: String, etBroken: Bool, etSeconds: Int, etMisses: Int) {
etDrills.append(ETDrillAttempt(id: UUID().uuidString, etSchemeId: etSchemeId, etDate: Date(), etBroken: etBroken, etSeconds: etSeconds, etMisses: etMisses))
etSaveHistory()
}

func etRecordClash(etHomeId: String, etAwayId: String, etHomeZones: Int, etAwayZones: Int) {
etClashes.append(ETClashRecord(id: UUID().uuidString, etHomeId: etHomeId, etAwayId: etAwayId, etDate: Date(), etHomeZones: etHomeZones, etAwayZones: etAwayZones))
etSaveHistory()
}

func etWipeHistory() {
etStudies = []
etDrills = []
etClashes = []
etSaveHistory()
}

func etLeaveClub() {
let etDefaults = UserDefaults.standard
etDefaults.removeObject(forKey: ETStore.etProfileKey)
etDefaults.removeObject(forKey: ETStore.etStudiesKey)
etDefaults.removeObject(forKey: ETStore.etDrillsKey)
etDefaults.removeObject(forKey: ETStore.etClashesKey)
etDefaults.removeObject(forKey: ETStore.etTempoKey)
etDefaults.removeObject(forKey: ETStore.etOverloadKey)
etDefaults.removeObject(forKey: ETHaptics.etEnabledKey)
etStudies = []
etDrills = []
etClashes = []
etHapticsOn = true
etTempo = ETTempo.etMatch
etShowOverload = true
etProfile = nil
}

var etKitColor: Color {
return ETColor.etKit(etIndex: etProfile?.etKitIndex ?? 0)
}

var etSquadName: String {
return etProfile?.etSquadName ?? NSLocalizedString("onboarding.squad.placeholder", comment: "")
}

var etStudiedIds: Set<String> {
let etIds = etStudies.map { etRecord in
etRecord.etSchemeId
}
return Set(etIds)
}

var etMasteredIds: Set<String> {
let etBrokenDrills = etDrills.filter { etAttempt in
etAttempt.etBroken
}
let etIds = etBrokenDrills.map { etAttempt in
etAttempt.etSchemeId
}
return Set(etIds)
}

var etStartScheme: ETScheme? {
return ETSchemeLibrary.etStartScheme(etEra: etProfile?.etStartEra ?? 0, etTag: etProfile?.etStyleTag ?? 0)
}

var etHasHistory: Bool {
return etStudies.isEmpty == false || etDrills.isEmpty == false || etClashes.isEmpty == false
}

func etActivityCount(etDay: Date) -> Int {
let etCalendar = Calendar.current
let etStudyCount = etStudies.filter { etRecord in
etCalendar.isDate(etRecord.etDate, inSameDayAs: etDay)
}.count
let etDrillCount = etDrills.filter { etRecord in
etCalendar.isDate(etRecord.etDate, inSameDayAs: etDay)
}.count
let etClashCount = etClashes.filter { etRecord in
etCalendar.isDate(etRecord.etDate, inSameDayAs: etDay)
}.count
return etStudyCount + etDrillCount + etClashCount
}

func etActivityDays() -> [Date] {
let etToday = Calendar.current.startOfDay(for: Date())
return (0..<ETStore.etActivityWindowDays).reversed().compactMap { etOffset in
Calendar.current.date(byAdding: .day, value: -etOffset, to: etToday)
}
}

func etStreakDays() -> Int {
let etToday = Calendar.current.startOfDay(for: Date())
if (etActivityCount(etDay: etToday) > 0) {
return etStreak(etFromDay: etToday, etCount: 0)
}
if let etYesterday = Calendar.current.date(byAdding: .day, value: -1, to: etToday) {
return etStreak(etFromDay: etYesterday, etCount: 0)
}
return 0
}

func etStreak(etFromDay: Date, etCount: Int) -> Int {
if (etActivityCount(etDay: etFromDay) == 0) {
return etCount
}
if let etPrevious = Calendar.current.date(byAdding: .day, value: -1, to: etFromDay) {
return etStreak(etFromDay: etPrevious, etCount: etCount + 1)
}
return etCount + 1
}

func etBestSeconds(etSchemeId: String) -> Int? {
let etBrokenTimes = etDrills.filter { etAttempt in
etAttempt.etSchemeId == etSchemeId && etAttempt.etBroken
}.map { etAttempt in
etAttempt.etSeconds
}
return etBrokenTimes.min()
}
}
