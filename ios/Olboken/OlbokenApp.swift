import SwiftUI

@main
struct OlbokenApp: App {
    var body: some Scene {
        WindowGroup {
            BeerWebView()
                .ignoresSafeArea()
                .background(Color(red: 0.94, green: 0.66, blue: 0.11).ignoresSafeArea())
        }
    }
}
