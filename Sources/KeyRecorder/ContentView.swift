import AppKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var recorder: RecordingController

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.91, blue: 0.79),
                    Color(red: 0.90, green: 0.96, blue: 0.95),
                    Color(red: 0.83, green: 0.89, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Screen Recorder With Live Key Overlay")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                    Text("Pick a display, record it, and the app will float recent key presses on top so they are captured in the video.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                GroupBox {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Recorder")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))

                        Picker("Display", selection: $recorder.selectedDisplayID) {
                            ForEach(recorder.availableDisplays) { display in
                                Text(display.label).tag(Optional(display.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .disabled(recorder.isRecording)

                        HStack(spacing: 12) {
                            Button(recorder.isRecording ? "Stop Recording" : "Start Recording") {
                                recorder.toggleRecording()
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .disabled(recorder.selectedDisplayID == nil)

                            Button("Refresh Displays") {
                                recorder.refreshDisplays()
                            }
                            .buttonStyle(.bordered)
                            .disabled(recorder.isRecording)

                            if let lastSavedURL = recorder.lastSavedURL {
                                Button("Reveal Last Recording") {
                                    recorder.revealLastRecording()
                                }
                                .buttonStyle(.bordered)
                                .help(lastSavedURL.path)
                            }
                        }
                    }
                    .padding(16)
                }

                GroupBox {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Status")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Text(recorder.statusMessage)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .fixedSize(horizontal: false, vertical: true)

                        if let lastSavedURL = recorder.lastSavedURL {
                            Text(lastSavedURL.path)
                                .font(.system(size: 12, weight: .regular, design: .monospaced))
                                .foregroundColor(.secondary)
                                .textSelection(.enabled)
                        }
                    }
                    .padding(16)
                }

                GroupBox {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Before First Use")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Text("macOS will ask for Screen Recording permission so it can capture your display.")
                        Text("macOS will also ask for Accessibility permission so it can watch key presses outside the app.")
                        Text("The key overlay appears near the top of the chosen display and hides automatically when you stop recording.")
                    }
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .padding(16)
                }

                Spacer(minLength: 0)
            }
            .padding(28)
            .frame(minWidth: 720, minHeight: 520)
        }
        .onAppear {
            recorder.refreshDisplays()
        }
    }
}
