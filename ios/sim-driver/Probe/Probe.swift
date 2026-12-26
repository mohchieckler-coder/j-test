import SwiftUI

@main
struct Probe: App {
    var body: some Scene {
        WindowGroup {
            Link("Open local test", destination: URL(string: "http://127.0.0.1:8765/")!)
        }
    }
}
