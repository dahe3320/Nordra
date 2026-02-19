# Nordra - Construction planner/DIY App in Flutter SDK

A basic setup Flutter mobile application for managing construction and renovation projects. Plan and document your personal or team-based construction projects.

## Features

### Project Management
- Create and manage multiple renovation/construction projects
- Track project status (Planning, Active, Paused, Completed)
- Set project budgets and monitor costs
- Add project locations with GPS coordinates
- Upload project cover images

### Phase Management
- Break down projects into manageable phases
- Set start and end dates for each phase
- Add materials and tasks with quantities
- Mark phases as complete with checkboxes
- Assign contractors to specific phases
- Track phase completion progress

### Contractor Management
- Create contractor profiles with roles (Electrician, Plumber, Carpenter, etc.)
- Store contact information (phone, email)
- Assign contractors to projects and phases
- View contractor workload across projects

### Progress Logs
- Document project progress with timestamped entries
- Link logs to specific projects or phases
- Track costs associated with each log entry
- Add photos and voice notes
- Tag entries for easy filtering

### Interactive Map
- View all project locations on a map
- Display individual phase locations
- Track current GPS location
- Filter project markers

### Timeline View
- Visual project timeline
- See all phases in chronological order
- Track completion status
- View date ranges for each phase

## Design
- **Soft Mint** (#C8DFDA) and **Deep Teal** (#0F464C) primary colors
- **Construction Amber** (#F4A261) accents
- **Gradient backgrounds** and smooth animations
- **Custom splash screen** with brand logo
- **UI Typography:** Google Fonts (Rubik)

## Tech Stack
- **Framework:** Flutter 3.x
- **Language:** Dart
- **State Management:** Riverpod
- **Local Database:** Hive
- **Maps:** flutter_map with OpenStreetMap
- **Location Services:** Geolocator
- **Image Handling:** image_picker

## Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code
- Android/iOS emulator or physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/dahe3320/Nordra.git
   cd nordra

2. Install dependencies
   ```bash
   flutter pub get
   flutter pub run build_runner build --delete-conflicting-outputs
   flutter run
   
