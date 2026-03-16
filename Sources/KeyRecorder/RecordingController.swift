import AppKit
import AVFoundation
import ApplicationServices
import Combine
import Foundation

final class RecordingController: NSObject, ObservableObject {
    @Published var availableDisplays: [DisplayInfo] = []
    @Published var selectedDisplayID: CGDirectDisplayID?
    @Published var isRecording = false
    @Published var statusMessage = "Choose a display, then start recording."
    @Published var lastSavedURL: URL?

    private let overlayModel = OverlayModel()
    private let captureQueue = DispatchQueue(label: "KeyRecorder.capture")
    private var keyboardMonitor: KeyboardMonitor?
    private var overlayWindowController: OverlayWindowController?
    private var captureSession: AVCaptureSession?
    private var movieOutput: AVCaptureMovieFileOutput?

    override init() {
        super.init()
        refreshDisplays()
    }

    func refreshDisplays() {
        let displays = NSScreen.screens.compactMap { screen -> DisplayInfo? in
            guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
                return nil
            }

            return DisplayInfo(
                id: CGDirectDisplayID(number.uint32Value),
                name: screen.localizedName,
                size: screen.frame.size
            )
        }

        availableDisplays = displays

        if let selectedDisplayID = selectedDisplayID,
           displays.contains(where: { $0.id == selectedDisplayID }) {
            return
        }

        selectedDisplayID = displays.first?.id
    }

    func toggleRecording() {
        isRecording ? stopRecording() : startRecording()
    }

    func revealLastRecording() {
        guard let lastSavedURL = lastSavedURL else {
            return
        }

        NSWorkspace.shared.activateFileViewerSelecting([lastSavedURL])
    }

    private func startRecording() {
        guard let displayID = selectedDisplayID else {
            statusMessage = "Pick a display before you start recording."
            return
        }

        guard ensureScreenCapturePermission() else {
            statusMessage = "Screen Recording permission is required. Enable it in System Settings, then try again."
            return
        }

        guard ensureAccessibilityPermission() else {
            statusMessage = "Accessibility permission is required to capture keys. Enable it in System Settings, then try again."
            return
        }

        guard let screen = screen(for: displayID) else {
            statusMessage = "The selected display is no longer available."
            refreshDisplays()
            return
        }

        let outputURL: URL

        do {
            outputURL = try makeOutputURL()
        } catch {
            statusMessage = "Could not create an output file: \(error.localizedDescription)"
            return
        }

        overlayModel.clear()
        overlayWindowController = OverlayWindowController(screen: screen, model: overlayModel)
        overlayWindowController?.show()

        keyboardMonitor = KeyboardMonitor { [weak self] title in
            self?.overlayModel.push(title)
        }
        keyboardMonitor?.start()

        statusMessage = "Preparing recording..."
        lastSavedURL = nil

        captureQueue.async { [weak self] in
            self?.configureCaptureSession(displayID: displayID, outputURL: outputURL)
        }
    }

    private func stopRecording() {
        statusMessage = "Finishing recording..."
        keyboardMonitor?.stop()
        keyboardMonitor = nil

        captureQueue.async { [weak self] in
            self?.movieOutput?.stopRecording()
        }
    }

    private func configureCaptureSession(displayID: CGDirectDisplayID, outputURL: URL) {
        let session = AVCaptureSession()

        guard let screenInput = AVCaptureScreenInput(displayID: displayID) else {
            finishSetupFailure("Could not initialize screen capture for the selected display.")
            return
        }

        screenInput.minFrameDuration = CMTime(value: 1, timescale: 30)
        screenInput.capturesCursor = true
        screenInput.capturesMouseClicks = true

        guard session.canAddInput(screenInput) else {
            finishSetupFailure("Could not attach the selected display to the recorder.")
            return
        }

        let movieOutput = AVCaptureMovieFileOutput()

        guard session.canAddOutput(movieOutput) else {
            finishSetupFailure("Could not create the movie output.")
            return
        }

        session.beginConfiguration()
        session.sessionPreset = .high
        session.addInput(screenInput)
        session.addOutput(movieOutput)
        session.commitConfiguration()
        session.startRunning()

        captureSession = session
        self.movieOutput = movieOutput

        DispatchQueue.main.async { [weak self] in
            self?.isRecording = true
            self?.statusMessage = "Recording in progress. Press Stop Recording when you're done."
        }

        movieOutput.startRecording(to: outputURL, recordingDelegate: self)
    }

    private func finishSetupFailure(_ message: String) {
        captureSession?.stopRunning()
        captureSession = nil
        movieOutput = nil
        DispatchQueue.main.async { [weak self] in
            self?.overlayWindowController?.hide()
            self?.overlayWindowController = nil
            self?.overlayModel.clear()
            self?.keyboardMonitor?.stop()
            self?.keyboardMonitor = nil
            self?.isRecording = false
            self?.statusMessage = message
        }
    }

    private func finishRecording(error: Error?, outputURL: URL) {
        captureSession?.stopRunning()
        captureSession = nil
        movieOutput = nil
        DispatchQueue.main.async { [weak self] in
            self?.overlayWindowController?.hide()
            self?.overlayWindowController = nil
            self?.overlayModel.clear()
            self?.isRecording = false

            if let error = error {
                self?.lastSavedURL = nil
                self?.statusMessage = "Recording failed: \(error.localizedDescription)"
            } else {
                self?.lastSavedURL = outputURL
                self?.statusMessage = "Saved recording to \(outputURL.lastPathComponent)."
            }
        }
    }

    private func ensureScreenCapturePermission() -> Bool {
        if CGPreflightScreenCaptureAccess() {
            return true
        }

        return CGRequestScreenCaptureAccess()
    }

    private func ensureAccessibilityPermission() -> Bool {
        let options = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
        ] as CFDictionary

        return AXIsProcessTrustedWithOptions(options)
    }

    private func screen(for displayID: CGDirectDisplayID) -> NSScreen? {
        NSScreen.screens.first { screen in
            guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
                return false
            }

            return CGDirectDisplayID(number.uint32Value) == displayID
        }
    }

    private func makeOutputURL() throws -> URL {
        let fileManager = FileManager.default
        let moviesURL = fileManager.homeDirectoryForCurrentUser
            .appendingPathComponent("Movies", isDirectory: true)
            .appendingPathComponent("KeyRecorder", isDirectory: true)

        try fileManager.createDirectory(at: moviesURL, withIntermediateDirectories: true, attributes: nil)

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        let fileName = "recording-\(formatter.string(from: Date())).mov"

        return moviesURL.appendingPathComponent(fileName, isDirectory: false)
    }
}

extension RecordingController: AVCaptureFileOutputRecordingDelegate {
    func fileOutput(
        _ output: AVCaptureFileOutput,
        didFinishRecordingTo outputFileURL: URL,
        from connections: [AVCaptureConnection],
        error: Error?
    ) {
        finishRecording(error: error, outputURL: outputFileURL)
    }
}
