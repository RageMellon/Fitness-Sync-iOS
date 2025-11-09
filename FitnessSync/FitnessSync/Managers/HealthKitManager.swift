//
//  HealthKitManager.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import Foundation
import HealthKit

@MainActor
class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()

    private let healthStore = HKHealthStore()
    @Published var isAuthorized = false

    private var observerQueries: [HKObserverQuery] = []

    private init() {}

    // MARK: - Authorization

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device")
            return
        }

        let allTypes = getAllHealthKitTypes()

        do {
            try await healthStore.requestAuthorization(toShare: [], read: allTypes)
            isAuthorized = true
            print("HealthKit authorization granted")

            // Start observing all types
            await startObservingAllTypes()
        } catch {
            print("HealthKit authorization failed: \(error.localizedDescription)")
            isAuthorized = false
        }
    }

    // MARK: - Get All HealthKit Types

    private func getAllHealthKitTypes() -> Set<HKSampleType> {
        var types = Set<HKSampleType>()

        // Workout Type
        types.insert(HKWorkoutType.workoutType())

        // Quantity Types
        let quantityTypeIdentifiers: [HKQuantityTypeIdentifier] = [
            .stepCount,
            .distanceWalkingRunning,
            .distanceCycling,
            .distanceSwimming,
            .distanceWheelchair,
            .basalEnergyBurned,
            .activeEnergyBurned,
            .flightsClimbed,
            .nikeFuel,
            .appleExerciseTime,
            .pushCount,
            .distanceDownhillSnowSports,
            .appleStandTime,
            .vo2Max,
            .height,
            .bodyMass,
            .bodyMassIndex,
            .leanBodyMass,
            .bodyFatPercentage,
            .waistCircumference,
            .heartRate,
            .restingHeartRate,
            .walkingHeartRateAverage,
            .heartRateVariabilitySDNN,
            .oxygenSaturation,
            .bodyTemperature,
            .basalBodyTemperature,
            .bloodPressureSystolic,
            .bloodPressureDiastolic,
            .respiratoryRate,
            .bloodGlucose,
            .numberOfTimesFallen,
            .electrodermalActivity,
            .inhalerUsage,
            .insulinDelivery,
            .bloodAlcoholContent,
            .forcedVitalCapacity,
            .forcedExpiratoryVolume1,
            .peakExpiratoryFlowRate,
            .environmentalAudioExposure,
            .headphoneAudioExposure,
            .dietaryFatTotal,
            .dietaryFatPolyunsaturated,
            .dietaryFatMonounsaturated,
            .dietaryFatSaturated,
            .dietaryCholesterol,
            .dietarySodium,
            .dietaryCarbohydrates,
            .dietaryFiber,
            .dietarySugar,
            .dietaryEnergyConsumed,
            .dietaryProtein,
            .dietaryVitaminA,
            .dietaryVitaminB6,
            .dietaryVitaminB12,
            .dietaryVitaminC,
            .dietaryVitaminD,
            .dietaryVitaminE,
            .dietaryVitaminK,
            .dietaryCalcium,
            .dietaryIron,
            .dietaryThiamin,
            .dietaryRiboflavin,
            .dietaryNiacin,
            .dietaryFolate,
            .dietaryBiotin,
            .dietaryPantothenicAcid,
            .dietaryPhosphorus,
            .dietaryIodine,
            .dietaryMagnesium,
            .dietaryZinc,
            .dietarySelenium,
            .dietaryCopper,
            .dietaryManganese,
            .dietaryChromium,
            .dietaryMolybdenum,
            .dietaryChloride,
            .dietaryPotassium,
            .dietaryCaffeine,
            .dietaryWater,
            .uvExposure,
        ]

        for identifier in quantityTypeIdentifiers {
            if let type = HKQuantityType.quantityType(forIdentifier: identifier) {
                types.insert(type)
            }
        }

        // Category Types
        let categoryTypeIdentifiers: [HKCategoryTypeIdentifier] = [
            .sleepAnalysis,
            .appleStandHour,
            .cervicalMucusQuality,
            .ovulationTestResult,
            .menstrualFlow,
            .intermenstrualBleeding,
            .sexualActivity,
            .mindfulSession,
            .highHeartRateEvent,
            .lowHeartRateEvent,
            .irregularHeartRhythmEvent,
            .toothbrushingEvent,
            .handwashingEvent,
            .audioExposureEvent,
        ]

        for identifier in categoryTypeIdentifiers {
            if let type = HKCategoryType.categoryType(forIdentifier: identifier) {
                types.insert(type)
            }
        }

        // iOS 14+ types
        if #available(iOS 14.0, *) {
            if let walkingSteadiness = HKQuantityType.quantityType(forIdentifier: .appleWalkingSteadiness) {
                types.insert(walkingSteadiness)
            }
            if let walkingSpeed = HKQuantityType.quantityType(forIdentifier: .walkingSpeed) {
                types.insert(walkingSpeed)
            }
            if let walkingStepLength = HKQuantityType.quantityType(forIdentifier: .walkingStepLength) {
                types.insert(walkingStepLength)
            }
            if let walkingAsymmetryPercentage = HKQuantityType.quantityType(forIdentifier: .walkingAsymmetryPercentage) {
                types.insert(walkingAsymmetryPercentage)
            }
            if let walkingDoubleSupportPercentage = HKQuantityType.quantityType(forIdentifier: .walkingDoubleSupportPercentage) {
                types.insert(walkingDoubleSupportPercentage)
            }
            if let sixMinuteWalkTestDistance = HKQuantityType.quantityType(forIdentifier: .sixMinuteWalkTestDistance) {
                types.insert(sixMinuteWalkTestDistance)
            }
            if let stairAscentSpeed = HKQuantityType.quantityType(forIdentifier: .stairAscentSpeed) {
                types.insert(stairAscentSpeed)
            }
            if let stairDescentSpeed = HKQuantityType.quantityType(forIdentifier: .stairDescentSpeed) {
                types.insert(stairDescentSpeed)
            }
        }

        // iOS 16+ types
        if #available(iOS 16.0, *) {
            if let atrialFibrillationBurden = HKQuantityType.quantityType(forIdentifier: .atrialFibrillationBurden) {
                types.insert(atrialFibrillationBurden)
            }
            if let underwaterDepth = HKQuantityType.quantityType(forIdentifier: .underwaterDepth) {
                types.insert(underwaterDepth)
            }
            if let waterTemperature = HKQuantityType.quantityType(forIdentifier: .waterTemperature) {
                types.insert(waterTemperature)
            }
        }

        return types
    }

    // MARK: - Start Observing All Types

    private func startObservingAllTypes() async {
        let allTypes = getAllHealthKitTypes()

        for type in allTypes {
            startObserving(type: type)
        }
    }

    private func startObserving(type: HKSampleType) {
        let query = HKObserverQuery(sampleType: type, predicate: nil) { [weak self] query, completionHandler, error in
            guard let self = self else {
                completionHandler()
                return
            }

            if let error = error {
                print("Observer query error for \(type.identifier): \(error.localizedDescription)")
                completionHandler()
                return
            }

            // New data available, fetch and send it
            Task {
                await self.fetchAndSendNewData(for: type)
                completionHandler()
            }
        }

        healthStore.execute(query)
        observerQueries.append(query)

        // Enable background delivery
        healthStore.enableBackgroundDelivery(for: type, frequency: .immediate) { success, error in
            if let error = error {
                print("Background delivery error for \(type.identifier): \(error.localizedDescription)")
            } else if success {
                print("Background delivery enabled for \(type.identifier)")
            }
        }
    }

    // MARK: - Fetch and Send New Data

    private func fetchAndSendNewData(for type: HKSampleType) async {
        // Query for the most recent samples
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let limit = 10 // Fetch last 10 samples

        let query = HKSampleQuery(
            sampleType: type,
            predicate: nil,
            limit: limit,
            sortDescriptors: [sortDescriptor]
        ) { [weak self] query, samples, error in
            guard let self = self else { return }

            if let error = error {
                print("Sample query error for \(type.identifier): \(error.localizedDescription)")
                return
            }

            guard let samples = samples, !samples.isEmpty else {
                return
            }

            Task {
                // Send each sample
                for sample in samples {
                    await self.sendSample(sample)
                }
            }
        }

        healthStore.execute(query)
    }

    // MARK: - Send Sample

    private func sendSample(_ sample: HKSample) async {
        let typeIdentifier = sample.sampleType.identifier
        let jsonData = HealthKitSerializer.serializeSample(sample)

        let configs = await PersistenceManager.shared.getEnabledConfigurations()

        for config in configs {
            await NetworkManager.shared.sendHealthData(config, healthKitType: typeIdentifier, data: jsonData)
        }
    }
}
