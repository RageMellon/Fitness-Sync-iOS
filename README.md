# FitnessSync - iOS Health Data Sync App

A lightweight iOS app that automatically syncs all HealthKit data to user-configured endpoints.

## Features

- **Automatic Health Data Sync**: Monitors and sends all available HealthKit data types to your configured endpoints
- **Real-time Updates**: Uses HealthKit background delivery to send data as soon as it's available
- **Multiple Endpoints**: Configure multiple URLs to receive the same health data
- **Comprehensive Data**: Sends all available HealthKit details including workouts, quantity data, category data, metadata, device information, and more
- **Retry Logic**: Automatic retry with exponential backoff (2s, 4s, 8s) for failed requests
- **Debug Logs**: Built-in debug log viewer to monitor all requests and responses
- **Test Functionality**: Test all configured endpoints with a single button
- **Background Execution**: Continues syncing even when the app is not active

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.0+
- Physical device with HealthKit support (HealthKit is not available on simulators)

## Installation

1. Open `FitnessSync.xcodeproj` in Xcode
2. Select your development team in the project settings
3. Build and run on a physical iOS device

## Usage

### Adding Endpoints

1. Tap "Add Endpoint" on the main screen
2. Enter the following information:
   - **URL**: Base URL of your server (e.g., `https://api.example.com`)
   - **User ID**: Your unique identifier for this endpoint
   - **API Key** (optional): Bearer token for authentication
3. Tap "Add"

### Endpoint Format

Health data is sent to:
```
POST {url}/ios/{HKTypeIdentifier}/{userId}
```

Example:
```
POST https://api.example.com/ios/HKQuantityTypeIdentifierStepCount/user-123
```

### Testing Endpoints

Tap "Test All Endpoints" to send a GET request to each configured endpoint:
```
GET {url}/test
```

### Data Format

All health data is sent as JSON with the following structure:

```json
{
  "uuid": "sample-uuid",
  "sampleType": "HKQuantityTypeIdentifierStepCount",
  "startDate": "2025-11-09T12:00:00Z",
  "endDate": "2025-11-09T12:00:00Z",
  "device": {
    "name": "iPhone",
    "manufacturer": "Apple Inc.",
    "model": "iPhone15,2",
    "softwareVersion": "17.0"
  },
  "sourceRevision": {
    "source": {
      "name": "Health",
      "bundleIdentifier": "com.apple.Health"
    },
    "version": "17.0"
  },
  "metadata": {
    "HKMetadataKeyTimeZone": "America/New_York"
  },
  "quantityData": {
    "value": 1234,
    "unit": "count"
  }
}
```

For workouts, the structure includes additional fields:
```json
{
  "uuid": "workout-uuid",
  "sampleType": "HKWorkoutTypeIdentifier",
  "startDate": "2025-11-09T12:00:00Z",
  "endDate": "2025-11-09T13:00:00Z",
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
    "events": []
  }
}
```

## HealthKit Data Types

The app monitors and syncs ALL available HealthKit data types, including:

### Workouts
- All workout types (running, cycling, swimming, etc.)
- Workout events (laps, pauses, markers)
- Multi-sport workouts (iOS 16+)

### Quantity Types
- Activity: Steps, distance, flights climbed, active energy, exercise time
- Body Measurements: Height, weight, BMI, body fat percentage
- Vital Signs: Heart rate, blood pressure, respiratory rate, oxygen saturation, temperature
- Nutrition: Calories, macronutrients, vitamins, minerals
- Sleep: Sleep analysis
- Mobility: Walking speed, step length, walking steadiness (iOS 14+)
- And many more...

### Category Types
- Sleep analysis
- Mindful sessions
- Heart events (high/low/irregular)
- And more...

## Debug Logs

View all network requests in the "Debug Logs" tab:
- Request timestamp
- HTTP method (GET/POST)
- Endpoint
- Status code
- Success/failure status
- Retry count
- Error messages

Tap "Clear" to delete all logs.

## Background Execution

The app uses HealthKit background delivery to sync data even when:
- The app is not active
- The device is locked
- The app is in the background

iOS manages background execution automatically, so there's no need for manual intervention.

## Privacy & Permissions

On first launch, the app requests permission to read ALL available HealthKit data types. You can manage these permissions in:
- **Settings → Health → Data Access & Devices → FitnessSync**

The app:
- Only reads health data (never writes)
- Only sends data to your configured endpoints
- Stores endpoint configurations locally on device
- Does NOT collect or store health data itself

## API Headers

If an API key is configured, requests include:
```
Authorization: Bearer {apiKey}
Content-Type: application/json
```

## Troubleshooting

### Data not syncing
1. Ensure the app has HealthKit permissions in Settings
2. Check that endpoints are enabled
3. Verify endpoint URLs are correct
4. Check debug logs for error messages

### Test requests failing
- Verify the server is reachable
- Check that the `/test` endpoint exists
- Review API key configuration

### Background delivery not working
- Ensure Background Modes are enabled in Xcode
- HealthKit background delivery requires a physical device
- iOS may delay background delivery to preserve battery

## Development

### Project Structure
```
FitnessSync/
├── App/
│   ├── FitnessSyncApp.swift       # App entry point
│   └── Info.plist                  # App configuration
├── Models/
│   ├── URLConfiguration.swift      # Endpoint configuration model
│   └── DebugLogEntry.swift         # Debug log model
├── Managers/
│   ├── HealthKitManager.swift      # HealthKit integration
│   ├── NetworkManager.swift        # Network requests & retry logic
│   └── PersistenceManager.swift    # Local data persistence
├── Views/
│   ├── ContentView.swift           # Main tab view
│   ├── EndpointsView.swift         # Endpoint management
│   ├── AddEndpointView.swift       # Add endpoint form
│   ├── EditEndpointView.swift      # Edit endpoint form
│   ├── EndpointRowView.swift       # Endpoint list row
│   ├── DebugLogsView.swift         # Debug logs list
│   └── LogEntryRowView.swift       # Log entry row
└── Utilities/
    └── HealthKitSerializer.swift   # HealthKit to JSON conversion
```

## License

This project is open source and available for modification.

## Support

For issues or questions, please refer to the debug logs for diagnostic information.
