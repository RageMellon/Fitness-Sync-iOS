# FitnessSync API Documentation

This document details all HTTP requests that the FitnessSync iOS app sends to configured endpoints, including request formats, data types, and example payloads.

## Table of Contents

- [Overview](#overview)
- [Authentication](#authentication)
- [Test Endpoint](#test-endpoint)
- [Health Data Endpoints](#health-data-endpoints)
  - [Workout Data](#workout-data)
  - [Quantity Data](#quantity-data)
  - [Category Data](#category-data)
- [Complete List of HealthKit Endpoints](#complete-list-of-healthkit-endpoints)
- [Error Handling & Retries](#error-handling--retries)

---

## Overview

The FitnessSync app sends health data to your server in real-time as it becomes available from HealthKit. All requests follow a consistent pattern.

### Base URL Structure

All health data requests follow this pattern:
```
POST {BASE_URL}/ios/{HEALTHKIT_TYPE_IDENTIFIER}/{USER_ID}
```

**Components:**
- `BASE_URL`: Your configured endpoint URL (e.g., `https://api.example.com`)
- `HEALTHKIT_TYPE_IDENTIFIER`: Apple's HealthKit type identifier (e.g., `HKQuantityTypeIdentifierStepCount`)
- `USER_ID`: The unique user identifier you configured for this endpoint

**Example:**
```
POST https://api.example.com/ios/HKQuantityTypeIdentifierStepCount/user-12345
```

---

## Authentication

### Request Headers

All requests include the following headers:

```http
Content-Type: application/json
```

If an API key is configured for the endpoint:
```http
Authorization: Bearer YOUR_API_KEY
Content-Type: application/json
```

---

## Test Endpoint

### GET /test

Used to verify endpoint connectivity when the user taps "Test All Endpoints".

**Request:**
```http
GET https://api.example.com/test
Authorization: Bearer YOUR_API_KEY (if configured)
```

**Expected Response:**
- Status: `200 OK` or any 2xx status code
- Body: Any valid response (app doesn't parse the body)

---

## Health Data Endpoints

### Common Fields

All health data payloads include these common fields:

```json
{
  "uuid": "string",              // Unique identifier for this sample
  "sampleType": "string",        // HealthKit type identifier
  "startDate": "ISO8601",        // When the sample started
  "endDate": "ISO8601",          // When the sample ended
  "device": { },                 // Device information (if available)
  "sourceRevision": { },         // Source app information
  "metadata": { }                // Additional metadata (if available)
}
```

### Device Object

```json
{
  "device": {
    "name": "iPhone",                           // Device name
    "manufacturer": "Apple Inc.",                // Manufacturer
    "model": "iPhone15,2",                       // Model identifier
    "hardwareVersion": "iPhone15,2",             // Hardware version
    "firmwareVersion": "1.0",                    // Firmware version (if available)
    "softwareVersion": "17.0",                   // Software version
    "localIdentifier": "...",                    // Local identifier (if available)
    "udiDeviceIdentifier": "..."                 // UDI identifier (if available)
  }
}
```

### Source Revision Object

```json
{
  "sourceRevision": {
    "source": {
      "name": "Health",                          // App name
      "bundleIdentifier": "com.apple.Health"     // Bundle ID
    },
    "version": "17.0",                           // App version
    "productType": "iPhone15,2",                 // Product type
    "operatingSystemVersion": {
      "majorVersion": 17,
      "minorVersion": 0,
      "patchVersion": 0
    }
  }
}
```

---

## Workout Data

### Endpoint
```
POST {BASE_URL}/ios/HKWorkoutTypeIdentifier/{USER_ID}
```

### Example Request

```http
POST https://api.example.com/ios/HKWorkoutTypeIdentifier/user-12345
Content-Type: application/json
Authorization: Bearer YOUR_API_KEY

{
  "uuid": "E621E1F8-C36C-495A-93FC-0C247A3E6E5F",
  "sampleType": "HKWorkoutTypeIdentifier",
  "startDate": "2025-11-09T14:30:00Z",
  "endDate": "2025-11-09T15:30:00Z",
  "device": {
    "name": "Apple Watch",
    "manufacturer": "Apple Inc.",
    "model": "Watch6,1",
    "softwareVersion": "10.0"
  },
  "sourceRevision": {
    "source": {
      "name": "Workout",
      "bundleIdentifier": "com.apple.fitness"
    },
    "version": "1.0"
  },
  "metadata": {
    "HKIndoorWorkout": false,
    "HKWeatherTemperature": "72 degF",
    "HKWeatherHumidity": "65 %"
  },
  "workoutData": {
    "workoutActivityType": 37,
    "workoutActivityTypeName": "Running",
    "duration": 3600,
    "totalDistance": {
      "value": 5000,
      "unit": "meters"
    },
    "totalEnergyBurned": {
      "value": 450,
      "unit": "kcal"
    },
    "totalSwimmingStrokeCount": null,
    "totalFlightsClimbed": null,
    "events": [
      {
        "type": 3,
        "typeName": "Lap",
        "dateInterval": {
          "start": "2025-11-09T14:45:00Z",
          "duration": 900
        }
      }
    ],
    "workoutActivities": []
  }
}
```

### Workout Activity Types

| Type | Name |
|------|------|
| 1 | American Football |
| 2 | Archery |
| 3 | Australian Football |
| 13 | Cycling |
| 16 | Elliptical |
| 20 | Functional Strength Training |
| 24 | Hiking |
| 35 | Mixed Metabolic Cardio Training |
| 37 | Running |
| 52 | Traditional Strength Training |
| 71 | Walking |
| 82 | Swimming |
| 46 | Yoga |
| ... | (See complete list below) |

---

## Quantity Data

### Activity & Fitness

#### Steps
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierStepCount/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "ABC-123",
  "sampleType": "HKQuantityTypeIdentifierStepCount",
  "startDate": "2025-11-09T12:00:00Z",
  "endDate": "2025-11-09T12:01:00Z",
  "sourceRevision": { "..." },
  "metadata": {},
  "quantityData": {
    "value": 52,
    "unit": "count"
  }
}
```

#### Distance Walking/Running
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierDistanceWalkingRunning/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "DEF-456",
  "sampleType": "HKQuantityTypeIdentifierDistanceWalkingRunning",
  "startDate": "2025-11-09T12:00:00Z",
  "endDate": "2025-11-09T12:15:00Z",
  "quantityData": {
    "value": 1200.5,
    "unit": "meters"
  }
}
```

#### Active Energy Burned
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierActiveEnergyBurned/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "GHI-789",
  "sampleType": "HKQuantityTypeIdentifierActiveEnergyBurned",
  "startDate": "2025-11-09T12:00:00Z",
  "endDate": "2025-11-09T12:30:00Z",
  "quantityData": {
    "value": 125.5,
    "unit": "kcal"
  }
}
```

#### Flights Climbed
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierFlightsClimbed/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "JKL-012",
  "sampleType": "HKQuantityTypeIdentifierFlightsClimbed",
  "startDate": "2025-11-09T09:00:00Z",
  "endDate": "2025-11-09T09:05:00Z",
  "quantityData": {
    "value": 3,
    "unit": "count"
  }
}
```

### Body Measurements

#### Weight
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierBodyMass/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "MNO-345",
  "sampleType": "HKQuantityTypeIdentifierBodyMass",
  "startDate": "2025-11-09T08:00:00Z",
  "endDate": "2025-11-09T08:00:00Z",
  "quantityData": {
    "value": 70.5,
    "unit": "kg"
  }
}
```

#### Height
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierHeight/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "PQR-678",
  "sampleType": "HKQuantityTypeIdentifierHeight",
  "startDate": "2025-11-09T08:00:00Z",
  "endDate": "2025-11-09T08:00:00Z",
  "quantityData": {
    "value": 1.75,
    "unit": "meters"
  }
}
```

#### Body Mass Index
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierBodyMassIndex/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "STU-901",
  "sampleType": "HKQuantityTypeIdentifierBodyMassIndex",
  "startDate": "2025-11-09T08:00:00Z",
  "endDate": "2025-11-09T08:00:00Z",
  "quantityData": {
    "value": 23.0,
    "unit": "count"
  }
}
```

### Vital Signs

#### Heart Rate
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierHeartRate/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "VWX-234",
  "sampleType": "HKQuantityTypeIdentifierHeartRate",
  "startDate": "2025-11-09T14:30:00Z",
  "endDate": "2025-11-09T14:30:00Z",
  "device": {
    "name": "Apple Watch",
    "model": "Watch6,1"
  },
  "quantityData": {
    "value": 72,
    "unit": "count/min"
  }
}
```

#### Blood Pressure (Systolic & Diastolic)
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierBloodPressureSystolic/{USER_ID}
POST {BASE_URL}/ios/HKQuantityTypeIdentifierBloodPressureDiastolic/{USER_ID}
```

**Example Payload (Systolic):**
```json
{
  "uuid": "YZA-567",
  "sampleType": "HKQuantityTypeIdentifierBloodPressureSystolic",
  "startDate": "2025-11-09T09:00:00Z",
  "endDate": "2025-11-09T09:00:00Z",
  "quantityData": {
    "value": 120,
    "unit": "mmHg"
  }
}
```

#### Oxygen Saturation
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierOxygenSaturation/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "BCD-890",
  "sampleType": "HKQuantityTypeIdentifierOxygenSaturation",
  "startDate": "2025-11-09T22:00:00Z",
  "endDate": "2025-11-09T22:00:00Z",
  "quantityData": {
    "value": 0.98,
    "unit": "%"
  }
}
```

#### Respiratory Rate
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierRespiratoryRate/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "EFG-123",
  "sampleType": "HKQuantityTypeIdentifierRespiratoryRate",
  "startDate": "2025-11-09T22:30:00Z",
  "endDate": "2025-11-09T22:30:00Z",
  "quantityData": {
    "value": 16,
    "unit": "count/min"
  }
}
```

#### Body Temperature
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierBodyTemperature/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "HIJ-456",
  "sampleType": "HKQuantityTypeIdentifierBodyTemperature",
  "startDate": "2025-11-09T08:00:00Z",
  "endDate": "2025-11-09T08:00:00Z",
  "quantityData": {
    "value": 36.6,
    "unit": "degC"
  }
}
```

### Nutrition

#### Dietary Energy
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierDietaryEnergyConsumed/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "KLM-789",
  "sampleType": "HKQuantityTypeIdentifierDietaryEnergyConsumed",
  "startDate": "2025-11-09T12:00:00Z",
  "endDate": "2025-11-09T12:00:00Z",
  "metadata": {
    "HKFoodType": "Lunch"
  },
  "quantityData": {
    "value": 650,
    "unit": "kcal"
  }
}
```

#### Dietary Protein
```
POST {BASE_URL}/ios/HKQuantityTypeIdentifierDietaryProtein/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "NOP-012",
  "sampleType": "HKQuantityTypeIdentifierDietaryProtein",
  "startDate": "2025-11-09T12:00:00Z",
  "endDate": "2025-11-09T12:00:00Z",
  "quantityData": {
    "value": 25.5,
    "unit": "g"
  }
}
```

---

## Category Data

Category samples represent states or events rather than measured quantities.

### Sleep Analysis
```
POST {BASE_URL}/ios/HKCategoryTypeIdentifierSleepAnalysis/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "QRS-345",
  "sampleType": "HKCategoryTypeIdentifierSleepAnalysis",
  "startDate": "2025-11-09T22:00:00Z",
  "endDate": "2025-11-09T06:00:00Z",
  "categoryData": {
    "value": 0,
    "categoryType": "HKCategoryTypeIdentifierSleepAnalysis",
    "valueDescription": "In Bed"
  }
}
```

**Sleep Values:**
- `0` - In Bed
- `1` - Asleep (Unspecified)
- `2` - Awake
- `3` - Asleep (Core) - iOS 16+
- `4` - Asleep (Deep) - iOS 16+
- `5` - Asleep (REM) - iOS 16+

### Mindful Session
```
POST {BASE_URL}/ios/HKCategoryTypeIdentifierMindfulSession/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "TUV-678",
  "sampleType": "HKCategoryTypeIdentifierMindfulSession",
  "startDate": "2025-11-09T07:00:00Z",
  "endDate": "2025-11-09T07:10:00Z",
  "categoryData": {
    "value": 0,
    "categoryType": "HKCategoryTypeIdentifierMindfulSession",
    "valueDescription": "0"
  }
}
```

### Apple Stand Hour
```
POST {BASE_URL}/ios/HKCategoryTypeIdentifierAppleStandHour/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "WXY-901",
  "sampleType": "HKCategoryTypeIdentifierAppleStandHour",
  "startDate": "2025-11-09T09:00:00Z",
  "endDate": "2025-11-09T10:00:00Z",
  "categoryData": {
    "value": 0,
    "categoryType": "HKCategoryTypeIdentifierAppleStandHour",
    "valueDescription": "Stood"
  }
}
```

**Stand Hour Values:**
- `0` - Stood
- `1` - Idle

### Heart Events

#### High Heart Rate Event
```
POST {BASE_URL}/ios/HKCategoryTypeIdentifierHighHeartRateEvent/{USER_ID}
```

#### Low Heart Rate Event
```
POST {BASE_URL}/ios/HKCategoryTypeIdentifierLowHeartRateEvent/{USER_ID}
```

#### Irregular Heart Rhythm Event
```
POST {BASE_URL}/ios/HKCategoryTypeIdentifierIrregularHeartRhythmEvent/{USER_ID}
```

**Example Payload:**
```json
{
  "uuid": "ZAB-234",
  "sampleType": "HKCategoryTypeIdentifierHighHeartRateEvent",
  "startDate": "2025-11-09T14:30:00Z",
  "endDate": "2025-11-09T14:30:00Z",
  "device": {
    "name": "Apple Watch"
  },
  "categoryData": {
    "value": 0,
    "categoryType": "HKCategoryTypeIdentifierHighHeartRateEvent",
    "valueDescription": "0"
  }
}
```

---

## Complete List of HealthKit Endpoints

### Workout
- `HKWorkoutTypeIdentifier`

### Activity & Fitness
- `HKQuantityTypeIdentifierStepCount`
- `HKQuantityTypeIdentifierDistanceWalkingRunning`
- `HKQuantityTypeIdentifierDistanceCycling`
- `HKQuantityTypeIdentifierDistanceSwimming`
- `HKQuantityTypeIdentifierDistanceWheelchair`
- `HKQuantityTypeIdentifierDistanceDownhillSnowSports`
- `HKQuantityTypeIdentifierBasalEnergyBurned`
- `HKQuantityTypeIdentifierActiveEnergyBurned`
- `HKQuantityTypeIdentifierFlightsClimbed`
- `HKQuantityTypeIdentifierNikeFuel`
- `HKQuantityTypeIdentifierAppleExerciseTime`
- `HKQuantityTypeIdentifierAppleStandTime`
- `HKQuantityTypeIdentifierPushCount`

### Body Measurements
- `HKQuantityTypeIdentifierHeight`
- `HKQuantityTypeIdentifierBodyMass`
- `HKQuantityTypeIdentifierBodyMassIndex`
- `HKQuantityTypeIdentifierLeanBodyMass`
- `HKQuantityTypeIdentifierBodyFatPercentage`
- `HKQuantityTypeIdentifierWaistCircumference`

### Vital Signs
- `HKQuantityTypeIdentifierHeartRate`
- `HKQuantityTypeIdentifierRestingHeartRate`
- `HKQuantityTypeIdentifierWalkingHeartRateAverage`
- `HKQuantityTypeIdentifierHeartRateVariabilitySDNN`
- `HKQuantityTypeIdentifierOxygenSaturation`
- `HKQuantityTypeIdentifierBodyTemperature`
- `HKQuantityTypeIdentifierBasalBodyTemperature`
- `HKQuantityTypeIdentifierBloodPressureSystolic`
- `HKQuantityTypeIdentifierBloodPressureDiastolic`
- `HKQuantityTypeIdentifierRespiratoryRate`

### Results
- `HKQuantityTypeIdentifierBloodGlucose`
- `HKQuantityTypeIdentifierNumberOfTimesFallen`
- `HKQuantityTypeIdentifierElectrodermalActivity`
- `HKQuantityTypeIdentifierInhalerUsage`
- `HKQuantityTypeIdentifierInsulinDelivery`
- `HKQuantityTypeIdentifierBloodAlcoholContent`
- `HKQuantityTypeIdentifierForcedVitalCapacity`
- `HKQuantityTypeIdentifierForcedExpiratoryVolume1`
- `HKQuantityTypeIdentifierPeakExpiratoryFlowRate`

### Hearing
- `HKQuantityTypeIdentifierEnvironmentalAudioExposure`
- `HKQuantityTypeIdentifierHeadphoneAudioExposure`

### Nutrition
- `HKQuantityTypeIdentifierDietaryFatTotal`
- `HKQuantityTypeIdentifierDietaryFatPolyunsaturated`
- `HKQuantityTypeIdentifierDietaryFatMonounsaturated`
- `HKQuantityTypeIdentifierDietaryFatSaturated`
- `HKQuantityTypeIdentifierDietaryCholesterol`
- `HKQuantityTypeIdentifierDietarySodium`
- `HKQuantityTypeIdentifierDietaryCarbohydrates`
- `HKQuantityTypeIdentifierDietaryFiber`
- `HKQuantityTypeIdentifierDietarySugar`
- `HKQuantityTypeIdentifierDietaryEnergyConsumed`
- `HKQuantityTypeIdentifierDietaryProtein`
- `HKQuantityTypeIdentifierDietaryVitaminA`
- `HKQuantityTypeIdentifierDietaryVitaminB6`
- `HKQuantityTypeIdentifierDietaryVitaminB12`
- `HKQuantityTypeIdentifierDietaryVitaminC`
- `HKQuantityTypeIdentifierDietaryVitaminD`
- `HKQuantityTypeIdentifierDietaryVitaminE`
- `HKQuantityTypeIdentifierDietaryVitaminK`
- `HKQuantityTypeIdentifierDietaryCalcium`
- `HKQuantityTypeIdentifierDietaryIron`
- `HKQuantityTypeIdentifierDietaryThiamin`
- `HKQuantityTypeIdentifierDietaryRiboflavin`
- `HKQuantityTypeIdentifierDietaryNiacin`
- `HKQuantityTypeIdentifierDietaryFolate`
- `HKQuantityTypeIdentifierDietaryBiotin`
- `HKQuantityTypeIdentifierDietaryPantothenicAcid`
- `HKQuantityTypeIdentifierDietaryPhosphorus`
- `HKQuantityTypeIdentifierDietaryIodine`
- `HKQuantityTypeIdentifierDietaryMagnesium`
- `HKQuantityTypeIdentifierDietaryZinc`
- `HKQuantityTypeIdentifierDietarySelenium`
- `HKQuantityTypeIdentifierDietaryCopper`
- `HKQuantityTypeIdentifierDietaryManganese`
- `HKQuantityTypeIdentifierDietaryChromium`
- `HKQuantityTypeIdentifierDietaryMolybdenum`
- `HKQuantityTypeIdentifierDietaryChloride`
- `HKQuantityTypeIdentifierDietaryPotassium`
- `HKQuantityTypeIdentifierDietaryCaffeine`
- `HKQuantityTypeIdentifierDietaryWater`

### Other
- `HKQuantityTypeIdentifierUVExposure`
- `HKQuantityTypeIdentifierVO2Max`

### Mobility (iOS 14+)
- `HKQuantityTypeIdentifierAppleWalkingSteadiness`
- `HKQuantityTypeIdentifierWalkingSpeed`
- `HKQuantityTypeIdentifierWalkingStepLength`
- `HKQuantityTypeIdentifierWalkingAsymmetryPercentage`
- `HKQuantityTypeIdentifierWalkingDoubleSupportPercentage`
- `HKQuantityTypeIdentifierSixMinuteWalkTestDistance`
- `HKQuantityTypeIdentifierStairAscentSpeed`
- `HKQuantityTypeIdentifierStairDescentSpeed`

### Heart (iOS 16+)
- `HKQuantityTypeIdentifierAtrialFibrillationBurden`

### Underwater (iOS 16+)
- `HKQuantityTypeIdentifierUnderwaterDepth`
- `HKQuantityTypeIdentifierWaterTemperature`

### Category Types
- `HKCategoryTypeIdentifierSleepAnalysis`
- `HKCategoryTypeIdentifierAppleStandHour`
- `HKCategoryTypeIdentifierCervicalMucusQuality`
- `HKCategoryTypeIdentifierOvulationTestResult`
- `HKCategoryTypeIdentifierMenstrualFlow`
- `HKCategoryTypeIdentifierIntermenstrualBleeding`
- `HKCategoryTypeIdentifierSexualActivity`
- `HKCategoryTypeIdentifierMindfulSession`
- `HKCategoryTypeIdentifierHighHeartRateEvent`
- `HKCategoryTypeIdentifierLowHeartRateEvent`
- `HKCategoryTypeIdentifierIrregularHeartRhythmEvent`
- `HKCategoryTypeIdentifierToothbrushingEvent`
- `HKCategoryTypeIdentifierHandwashingEvent`
- `HKCategoryTypeIdentifierAudioExposureEvent`

---

## Error Handling & Retries

### Retry Logic

The app automatically retries failed requests with exponential backoff:

1. **First attempt** - Immediate
2. **Retry 1** - After 2 seconds
3. **Retry 2** - After 4 seconds
4. **Retry 3** - After 8 seconds
5. **Give up** - After 3 failed retries

### Expected Status Codes

**Success:**
- `200 OK` - Request processed successfully
- `201 Created` - Data created successfully
- `202 Accepted` - Request accepted for processing
- Any `2xx` status code is considered success

**Retry-able Errors:**
- `500 Internal Server Error` - Will retry
- `502 Bad Gateway` - Will retry
- `503 Service Unavailable` - Will retry
- `504 Gateway Timeout` - Will retry
- Network timeouts - Will retry
- Connection errors - Will retry

**Non-retry-able Errors:**
- `400 Bad Request` - Will NOT retry (after 3 attempts)
- `401 Unauthorized` - Will NOT retry (after 3 attempts)
- `403 Forbidden` - Will NOT retry (after 3 attempts)
- `404 Not Found` - Will NOT retry (after 3 attempts)

All errors (retry-able and non-retry-able) are logged in the app's debug logs.

---

## Request Frequency

### Real-time Updates
- Health data is sent **immediately** when HealthKit reports new data
- No throttling or batching (unless implemented on your server)
- Multiple samples of the same type can arrive rapidly if the user logs multiple activities

### Background Delivery
- iOS manages background delivery frequency
- May be delayed to preserve battery life
- Delivery frequency set to `.immediate` in the app, but iOS may batch updates

### Example Scenarios

**Scenario 1: User completes a workout**
```
1. Workout ends
2. HealthKit processes workout
3. App receives workout sample within seconds
4. App sends POST request immediately
5. Multiple related samples may follow:
   - Heart rate samples during workout
   - Active energy burned
   - Distance covered
   - etc.
```

**Scenario 2: User takes 1000 steps**
```
1. HealthKit aggregates step data
2. App receives step count sample
3. App sends POST request
4. May receive multiple step samples per hour depending on activity
```

**Scenario 3: Continuous heart rate monitoring**
```
1. Apple Watch monitors heart rate
2. HealthKit saves samples (typically every few minutes during activity)
3. App receives each sample
4. App sends POST for each sample (could be dozens per hour during exercise)
```

---

## Server Implementation Guidelines

### Recommended Endpoint Structure

```
POST /ios/:healthKitType/:userId
```

**Example Implementation (Node.js/Express):**

```javascript
app.post('/ios/:healthKitType/:userId', async (req, res) => {
  const { healthKitType, userId } = req.params;
  const healthData = req.body;

  // Validate API key
  const apiKey = req.headers.authorization?.replace('Bearer ', '');
  if (!isValidApiKey(apiKey, userId)) {
    return res.status(401).json({ error: 'Unauthorized' });
  }

  // Store data in database
  await db.healthData.insert({
    userId,
    type: healthKitType,
    data: healthData,
    receivedAt: new Date()
  });

  res.status(200).json({ success: true });
});

app.get('/test', (req, res) => {
  res.status(200).json({ status: 'ok' });
});
```

### Database Schema Recommendation

```sql
CREATE TABLE health_data (
  id UUID PRIMARY KEY,
  user_id VARCHAR(255) NOT NULL,
  healthkit_type VARCHAR(255) NOT NULL,
  sample_uuid VARCHAR(255) UNIQUE,
  start_date TIMESTAMP,
  end_date TIMESTAMP,
  data JSONB,
  received_at TIMESTAMP DEFAULT NOW(),
  INDEX idx_user_type (user_id, healthkit_type),
  INDEX idx_start_date (start_date)
);
```

### Deduplication

Use the `uuid` field from the payload to prevent duplicate processing:

```javascript
const existingSample = await db.healthData.findOne({
  sample_uuid: healthData.uuid
});

if (existingSample) {
  return res.status(200).json({ success: true, message: 'Duplicate' });
}
```

---

## Security Considerations

1. **Always validate the API key** for each request
2. **Rate limit** endpoints to prevent abuse
3. **Validate user_id** matches the authenticated user
4. **Sanitize inputs** before storing in database
5. **Use HTTPS** for all endpoints (required)
6. **Log all requests** for audit purposes
7. **Implement CORS** if accessing from web applications
8. **Store sensitive data encrypted** at rest

---

## Testing Your Implementation

### Using curl

**Test endpoint:**
```bash
curl -X GET https://api.example.com/test \
  -H "Authorization: Bearer YOUR_API_KEY"
```

**Simulate step count:**
```bash
curl -X POST https://api.example.com/ios/HKQuantityTypeIdentifierStepCount/user-12345 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{
    "uuid": "TEST-123",
    "sampleType": "HKQuantityTypeIdentifierStepCount",
    "startDate": "2025-11-09T12:00:00Z",
    "endDate": "2025-11-09T12:01:00Z",
    "quantityData": {
      "value": 52,
      "unit": "count"
    }
  }'
```

### Using the App

1. Configure your endpoint in the app
2. Tap "Test All Endpoints" to verify connectivity
3. Go for a walk or log a workout
4. Check the Debug Logs tab to see requests
5. Verify data arrives at your server

---

## Support & Troubleshooting

### Common Issues

**No data arriving:**
- Check HealthKit permissions in iOS Settings
- Verify endpoint URLs are correct and accessible
- Check debug logs in the app
- Ensure your server returns 200 OK

**Duplicate data:**
- Implement deduplication using the `uuid` field
- HealthKit may send the same sample multiple times

**Too much data:**
- Implement server-side filtering based on `sampleType`
- Use timestamps to ignore old data
- Implement rate limiting

**Authentication failures:**
- Verify API key is configured correctly in app
- Check server logs for authorization errors
- Ensure Bearer token format is correct

---

## Changelog

### Version 1.0 (2025-11-09)
- Initial implementation
- Support for all iOS 16+ HealthKit types
- Automatic retry logic
- Background delivery support
