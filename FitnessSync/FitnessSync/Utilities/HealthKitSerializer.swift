//
//  HealthKitSerializer.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import Foundation
import HealthKit
import CoreLocation

class HealthKitSerializer {

    static func serializeSample(_ sample: HKSample) -> [String: Any] {
        var data: [String: Any] = [:]

        // Common properties for all samples
        data["uuid"] = sample.uuid.uuidString
        data["sampleType"] = sample.sampleType.identifier
        data["startDate"] = ISO8601DateFormatter().string(from: sample.startDate)
        data["endDate"] = ISO8601DateFormatter().string(from: sample.endDate)

        // Device information
        if let device = sample.device {
            data["device"] = serializeDevice(device)
        }

        // Source information
        data["sourceRevision"] = serializeSourceRevision(sample.sourceRevision)

        // Metadata
        if let metadata = sample.metadata, !metadata.isEmpty {
            data["metadata"] = serializeMetadata(metadata)
        }

        // Type-specific serialization
        if let workout = sample as? HKWorkout {
            data["workoutData"] = serializeWorkout(workout)
        } else if let quantitySample = sample as? HKQuantitySample {
            data["quantityData"] = serializeQuantitySample(quantitySample)
        } else if let categorySample = sample as? HKCategorySample {
            data["categoryData"] = serializeCategorySample(categorySample)
        } else if let correlation = sample as? HKCorrelation {
            data["correlationData"] = serializeCorrelation(correlation)
        }

        return data
    }

    // MARK: - Workout Serialization

    private static func serializeWorkout(_ workout: HKWorkout) -> [String: Any] {
        var data: [String: Any] = [:]

        data["workoutActivityType"] = workout.workoutActivityType.rawValue
        data["workoutActivityTypeName"] = workoutActivityTypeName(workout.workoutActivityType)
        data["duration"] = workout.duration

        if let totalDistance = workout.totalDistance {
            data["totalDistance"] = [
                "value": totalDistance.doubleValue(for: .meter()),
                "unit": "meters"
            ]
        }

        if let totalEnergyBurned = workout.totalEnergyBurned {
            data["totalEnergyBurned"] = [
                "value": totalEnergyBurned.doubleValue(for: .kilocalorie()),
                "unit": "kcal"
            ]
        }

        if let totalSwimmingStrokeCount = workout.totalSwimmingStrokeCount {
            data["totalSwimmingStrokeCount"] = [
                "value": totalSwimmingStrokeCount.doubleValue(for: .count()),
                "unit": "count"
            ]
        }

        if let totalFlightsClimbed = workout.totalFlightsClimbed {
            data["totalFlightsClimbed"] = [
                "value": totalFlightsClimbed.doubleValue(for: .count()),
                "unit": "count"
            ]
        }

        // Workout events
        if let events = workout.workoutEvents, !events.isEmpty {
            data["events"] = events.map { serializeWorkoutEvent($0) }
        }

        // Workout activities (for multisport workouts)
        if #available(iOS 16.0, *) {
            if !workout.workoutActivities.isEmpty {
                data["workoutActivities"] = workout.workoutActivities.map { serializeWorkoutActivity($0) }
            }
        }

        return data
    }

    private static func serializeWorkoutEvent(_ event: HKWorkoutEvent) -> [String: Any] {
        var data: [String: Any] = [:]

        data["type"] = event.type.rawValue
        data["typeName"] = workoutEventTypeName(event.type)
        data["dateInterval"] = [
            "start": ISO8601DateFormatter().string(from: event.dateInterval.start),
            "duration": event.dateInterval.duration
        ]

        if let metadata = event.metadata, !metadata.isEmpty {
            data["metadata"] = serializeMetadata(metadata)
        }

        return data
    }

    @available(iOS 16.0, *)
    private static func serializeWorkoutActivity(_ activity: HKWorkoutActivity) -> [String: Any] {
        var data: [String: Any] = [:]

        data["uuid"] = activity.uuid.uuidString
        data["workoutActivityType"] = activity.workoutConfiguration.activityType.rawValue
        data["workoutActivityTypeName"] = workoutActivityTypeName(activity.workoutConfiguration.activityType)
        data["startDate"] = ISO8601DateFormatter().string(from: activity.startDate)
        data["endDate"] = ISO8601DateFormatter().string(from: activity.endDate)
        data["duration"] = activity.duration

        if let metadata = activity.metadata, !metadata.isEmpty {
            data["metadata"] = serializeMetadata(metadata)
        }

        return data
    }

    // MARK: - Quantity Sample Serialization

    private static func serializeQuantitySample(_ sample: HKQuantitySample) -> [String: Any] {
        var data: [String: Any] = [:]

        let quantity = sample.quantity
        let unit = preferredUnit(for: sample.quantityType)

        data["value"] = quantity.doubleValue(for: unit)
        data["unit"] = unit.unitString

        // Include count if applicable
        if sample.count > 1 {
            data["count"] = sample.count
        }

        return data
    }

    // MARK: - Category Sample Serialization

    private static func serializeCategorySample(_ sample: HKCategorySample) -> [String: Any] {
        var data: [String: Any] = [:]

        data["value"] = sample.value
        data["categoryType"] = sample.categoryType.identifier

        // Provide human-readable value interpretation
        data["valueDescription"] = categoryValueDescription(sample)

        return data
    }

    // MARK: - Correlation Serialization

    private static func serializeCorrelation(_ correlation: HKCorrelation) -> [String: Any] {
        var data: [String: Any] = [:]

        data["correlationType"] = correlation.correlationType.identifier

        // Serialize all objects in the correlation
        let objects = correlation.objects.map { serializeSample($0) }
        data["objects"] = objects

        return data
    }

    // MARK: - Device Serialization

    private static func serializeDevice(_ device: HKDevice) -> [String: Any] {
        var data: [String: Any] = [:]

        if let name = device.name {
            data["name"] = name
        }
        if let manufacturer = device.manufacturer {
            data["manufacturer"] = manufacturer
        }
        if let model = device.model {
            data["model"] = model
        }
        if let hardwareVersion = device.hardwareVersion {
            data["hardwareVersion"] = hardwareVersion
        }
        if let firmwareVersion = device.firmwareVersion {
            data["firmwareVersion"] = firmwareVersion
        }
        if let softwareVersion = device.softwareVersion {
            data["softwareVersion"] = softwareVersion
        }
        if let localIdentifier = device.localIdentifier {
            data["localIdentifier"] = localIdentifier
        }
        if let udiDeviceIdentifier = device.udiDeviceIdentifier {
            data["udiDeviceIdentifier"] = udiDeviceIdentifier
        }

        return data
    }

    // MARK: - Source Revision Serialization

    private static func serializeSourceRevision(_ sourceRevision: HKSourceRevision) -> [String: Any] {
        var data: [String: Any] = [:]

        data["source"] = [
            "name": sourceRevision.source.name,
            "bundleIdentifier": sourceRevision.source.bundleIdentifier
        ]

        if let version = sourceRevision.version {
            data["version"] = version
        }

        if #available(iOS 11.0, *) {
            if let productType = sourceRevision.productType {
                data["productType"] = productType
            }
        }

        if #available(iOS 11.0, *) {
            data["operatingSystemVersion"] = [
                "majorVersion": sourceRevision.operatingSystemVersion.majorVersion,
                "minorVersion": sourceRevision.operatingSystemVersion.minorVersion,
                "patchVersion": sourceRevision.operatingSystemVersion.patchVersion
            ]
        }

        return data
    }

    // MARK: - Metadata Serialization

    private static func serializeMetadata(_ metadata: [String: Any]) -> [String: Any] {
        var serialized: [String: Any] = [:]

        for (key, value) in metadata {
            if let stringValue = value as? String {
                serialized[key] = stringValue
            } else if let numberValue = value as? NSNumber {
                serialized[key] = numberValue
            } else if let dateValue = value as? Date {
                serialized[key] = ISO8601DateFormatter().string(from: dateValue)
            } else if let quantityValue = value as? HKQuantity {
                // Try to serialize HKQuantity objects
                serialized[key] = quantityValue.description
            } else {
                // Fallback to string representation
                serialized[key] = "\(value)"
            }
        }

        return serialized
    }

    // MARK: - Helper Methods

    private static func preferredUnit(for quantityType: HKQuantityType) -> HKUnit {
        switch quantityType.identifier {
        case HKQuantityTypeIdentifier.stepCount.rawValue,
             HKQuantityTypeIdentifier.flightsClimbed.rawValue,
             HKQuantityTypeIdentifier.pushCount.rawValue:
            return .count()

        case HKQuantityTypeIdentifier.distanceWalkingRunning.rawValue,
             HKQuantityTypeIdentifier.distanceCycling.rawValue,
             HKQuantityTypeIdentifier.distanceSwimming.rawValue,
             HKQuantityTypeIdentifier.distanceWheelchair.rawValue,
             HKQuantityTypeIdentifier.distanceDownhillSnowSports.rawValue:
            return .meter()

        case HKQuantityTypeIdentifier.activeEnergyBurned.rawValue,
             HKQuantityTypeIdentifier.basalEnergyBurned.rawValue:
            return .kilocalorie()

        case HKQuantityTypeIdentifier.heartRate.rawValue,
             HKQuantityTypeIdentifier.restingHeartRate.rawValue,
             HKQuantityTypeIdentifier.walkingHeartRateAverage.rawValue:
            return HKUnit.count().unitDivided(by: .minute())

        case HKQuantityTypeIdentifier.bodyMass.rawValue,
             HKQuantityTypeIdentifier.leanBodyMass.rawValue:
            return .gramUnit(with: .kilo)

        case HKQuantityTypeIdentifier.height.rawValue,
             HKQuantityTypeIdentifier.waistCircumference.rawValue:
            return .meter()

        case HKQuantityTypeIdentifier.bodyTemperature.rawValue,
             HKQuantityTypeIdentifier.basalBodyTemperature.rawValue:
            return .degreeCelsius()

        case HKQuantityTypeIdentifier.bloodPressureSystolic.rawValue,
             HKQuantityTypeIdentifier.bloodPressureDiastolic.rawValue:
            return .millimeterOfMercury()

        case HKQuantityTypeIdentifier.respiratoryRate.rawValue:
            return HKUnit.count().unitDivided(by: .minute())

        case HKQuantityTypeIdentifier.oxygenSaturation.rawValue,
             HKQuantityTypeIdentifier.bodyFatPercentage.rawValue:
            return .percent()

        case HKQuantityTypeIdentifier.bloodGlucose.rawValue:
            return HKUnit.gramUnit(with: .milli).unitDivided(by: .literUnit(with: .deci))

        case HKQuantityTypeIdentifier.appleExerciseTime.rawValue,
             HKQuantityTypeIdentifier.appleStandTime.rawValue:
            return .minute()

        default:
            // Return the default unit for the type
            if let defaultUnit = quantityType.defaultUnit {
                return defaultUnit
            }
            return .count()
        }
    }

    private static func workoutActivityTypeName(_ type: HKWorkoutActivityType) -> String {
        switch type {
        case .americanFootball: return "American Football"
        case .archery: return "Archery"
        case .australianFootball: return "Australian Football"
        case .badminton: return "Badminton"
        case .baseball: return "Baseball"
        case .basketball: return "Basketball"
        case .bowling: return "Bowling"
        case .boxing: return "Boxing"
        case .climbing: return "Climbing"
        case .cricket: return "Cricket"
        case .crossTraining: return "Cross Training"
        case .curling: return "Curling"
        case .cycling: return "Cycling"
        case .dance: return "Dance"
        case .danceInspiredTraining: return "Dance Inspired Training"
        case .elliptical: return "Elliptical"
        case .equestrianSports: return "Equestrian Sports"
        case .fencing: return "Fencing"
        case .fishing: return "Fishing"
        case .functionalStrengthTraining: return "Functional Strength Training"
        case .golf: return "Golf"
        case .gymnastics: return "Gymnastics"
        case .handball: return "Handball"
        case .hiking: return "Hiking"
        case .hockey: return "Hockey"
        case .hunting: return "Hunting"
        case .lacrosse: return "Lacrosse"
        case .martialArts: return "Martial Arts"
        case .mindAndBody: return "Mind and Body"
        case .mixedMetabolicCardioTraining: return "Mixed Metabolic Cardio Training"
        case .paddleSports: return "Paddle Sports"
        case .play: return "Play"
        case .preparationAndRecovery: return "Preparation and Recovery"
        case .racquetball: return "Racquetball"
        case .rowing: return "Rowing"
        case .rugby: return "Rugby"
        case .running: return "Running"
        case .sailing: return "Sailing"
        case .skatingSports: return "Skating Sports"
        case .snowSports: return "Snow Sports"
        case .soccer: return "Soccer"
        case .softball: return "Softball"
        case .squash: return "Squash"
        case .stairClimbing: return "Stair Climbing"
        case .surfingSports: return "Surfing Sports"
        case .swimming: return "Swimming"
        case .tableTennis: return "Table Tennis"
        case .tennis: return "Tennis"
        case .trackAndField: return "Track and Field"
        case .traditionalStrengthTraining: return "Traditional Strength Training"
        case .volleyball: return "Volleyball"
        case .walking: return "Walking"
        case .waterFitness: return "Water Fitness"
        case .waterPolo: return "Water Polo"
        case .waterSports: return "Water Sports"
        case .wrestling: return "Wrestling"
        case .yoga: return "Yoga"
        default: return "Other"
        }
    }

    private static func workoutEventTypeName(_ type: HKWorkoutEventType) -> String {
        switch type {
        case .pause: return "Pause"
        case .resume: return "Resume"
        case .lap: return "Lap"
        case .marker: return "Marker"
        case .motionPaused: return "Motion Paused"
        case .motionResumed: return "Motion Resumed"
        case .segment: return "Segment"
        case .pauseOrResumeRequest: return "Pause or Resume Request"
        @unknown default: return "Unknown"
        }
    }

    private static func categoryValueDescription(_ sample: HKCategorySample) -> String {
        let identifier = sample.categoryType.identifier
        let value = sample.value

        switch identifier {
        case HKCategoryTypeIdentifier.sleepAnalysis.rawValue:
            switch value {
            case HKCategoryValueSleepAnalysis.inBed.rawValue: return "In Bed"
            case HKCategoryValueSleepAnalysis.asleep.rawValue: return "Asleep"
            case HKCategoryValueSleepAnalysis.awake.rawValue: return "Awake"
            default:
                if #available(iOS 16.0, *) {
                    switch value {
                    case HKCategoryValueSleepAnalysis.asleepCore.rawValue: return "Asleep Core"
                    case HKCategoryValueSleepAnalysis.asleepDeep.rawValue: return "Asleep Deep"
                    case HKCategoryValueSleepAnalysis.asleepREM.rawValue: return "Asleep REM"
                    default: return "Unknown"
                    }
                }
                return "Unknown"
            }

        case HKCategoryTypeIdentifier.appleStandHour.rawValue:
            return value == HKCategoryValueAppleStandHour.stood.rawValue ? "Stood" : "Idle"

        case HKCategoryTypeIdentifier.menstrualFlow.rawValue:
            switch value {
            case HKCategoryValueMenstrualFlow.unspecified.rawValue: return "Unspecified"
            case HKCategoryValueMenstrualFlow.light.rawValue: return "Light"
            case HKCategoryValueMenstrualFlow.medium.rawValue: return "Medium"
            case HKCategoryValueMenstrualFlow.heavy.rawValue: return "Heavy"
            case HKCategoryValueMenstrualFlow.none.rawValue: return "None"
            default: return "Unknown"
            }

        default:
            return "\(value)"
        }
    }
}

// MARK: - HKQuantityType Extension

extension HKQuantityType {
    var defaultUnit: HKUnit? {
        // This is a helper to get default units
        // Implementation would depend on the specific type
        return nil
    }
}
