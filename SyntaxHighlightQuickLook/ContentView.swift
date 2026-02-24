import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "curlybraces")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("Syntax Highlight QuickLook")
                .font(.title)

            Text("The QuickLook extension is installed. Select a source code file in Finder and press Space to preview it with syntax highlighting.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 400)
        }
        .padding(40)
    }
}
