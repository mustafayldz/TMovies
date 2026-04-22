# TMovies

A simple iOS app that shows movies featuring Benedict Cumberbatch using the TMDB API.

The project uses both UIKit and SwiftUI. UIKit is used for the list screen, and SwiftUI is used for the detail screen.

---

## Setup Instructions

### Prerequisites

- Xcode 16+
- iOS 16+ simulator or device
- A TMDB API key

### Steps

1. Clone the repository
   ```bash
   git clone https://github.com/mustafayldz/TMovies.git
   cd TMovies
   ```

2. Open the project
   ```bash
   open TMovies.xcodeproj
   ```

3. Add your API key  
    The TMDB API key is stored in `Constants.swift` for simplicity. Since it is already exposed in the request URL, this is acceptable for this project. In a real app, I would store it securely (e.g. xcconfig or a secret manager).

   Open `TMovies/Core/Utils/Constants.swift` and replace:
   ```swift
   static let apiKey = "10bb773f8a7e80f478e8b5bd5b780f07"
   ```

4. Run the app  
   Select a simulator and press ⌘R

There are no third-party dependencies, so no extra setup is needed.

---

## Architecture

### Overview

TMovies/
├── App/
│   └── Root/
│       ├── AppRootView.swift
│       └── AppCoordinator.swift
├── Core/
│   ├── Network/
│   │   ├── APIClient.swift
│   │   ├── Endpoint.swift
│   │   └── NetworkError.swift
│   └── Utils/
│       ├── Constants.swift
│       └── ImageLoader.swift
└── Features/
    └── Movies/
        ├── Models/
        ├── Services/
        ├── Home/
        └── Details/

### Design Decisions

- Coordinator is used to handle navigation in one place instead of inside view controllers
- MVVM is used to separate business logic from UI, making the code easier to test, maintain, and scale as the app grows
- Protocols are used for services so they can be mocked in tests
- The list view model uses a state enum to represent loading, success, empty, and error states

---

## UIKit and SwiftUI

The project intentionally uses both.

UIKit is used for the movie list because it gives better control over pagination, cell reuse, and scrolling.

SwiftUI is used for the detail screen because the layout is easier to build (stretchy image, stacked content, horizontal lists).

A small bridge connects both worlds so SwiftUI can host the UIKit navigation controller.

---

## Libraries Used

There are no third-party libraries in this project.

Everything is built using Apple frameworks:

- UIKit for the list screen and navigation
- SwiftUI for the detail screen
- Foundation for networking and decoding
- Combine for simple state updates
- async/await for asynchronous work

I kept it dependency-free to avoid unnecessary complexity.

---

## What I Would Improve With More Time

Testing:
- Add more UI tests (right now only launch test exists)
- Add snapshot tests for UI components

Caching:
- Persist data to disk so the app works offline
- Improve image caching (currently memory-only)

Networking:
- Switch to Bearer token instead of API key in query
- Add retry logic for failed requests

Architecture:
- Move to newer observation APIs (iOS 17)
- Split parts of the app into modules if needed


---

## Challenges

Hybrid UIKit + SwiftUI navigation  
Connecting SwiftUI screens to a UIKit navigation stack was a bit tricky. The solution was to handle navigation through the coordinator and pass actions using closures.

Stretchy image  
Getting the stretch/parallax effect in SwiftUI took some trial and error with GeometryReader and scroll offsets.

Pagination with filtering  
Movies are loaded page by page, but filtering is applied locally. This required re-applying filters every time new data is loaded without breaking the UI state.

API key  
For simplicity, the API key is stored in code. In a real app, this would be handled more securely.
