import SwiftUI

@main
struct KeyRecorderApp: App {
    @StateObject private var recordingController = RecordingController()

    var body: some Scene {
        WindowGroup("KeyRecorder") {
            ContentView()
                .environmentObject(recordingController)
        }
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
