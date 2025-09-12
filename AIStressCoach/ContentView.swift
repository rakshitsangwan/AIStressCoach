import SwiftUI

struct ContentView: View {
    @State private var status: String = "Idle"

    var body: some View {
        VStack(spacing: 20) {
            Text("AIStressCoach - Demo").font(.headline)
            Text(status).font(.subheadline).foregroundColor(.secondary)

            Button("Create demo session") {
                status = "Requesting..."
                Task {
                    do {
                        // backend not wired yet — update AIService.baseURLString later
                        let resp = try await AIService.shared.createSession(
                            userId: "local-user",
                            type: "breathing",
                            context: ["mood":"neutral"]
                        )
                        print("Session script:", resp.script)
                        await MainActor.run { status = "Got session: \(resp.duration_seconds)s" }
                    } catch {
                        print("Create session error:", error)
                        await MainActor.run { status = "Error (check console)" }
                    }
                }
            }

            Spacer()
        }
        .padding()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
