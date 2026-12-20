import SwiftUI
import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    private var mainMenuObservation: NSKeyValueObservation?

    func applicationWillFinishLaunching(_ notification: Notification) {
        // Disables automatic window tabbing to completely remove tab-related system menu bar items (like Show Tab Bar)
        NSWindow.allowsAutomaticWindowTabbing = false
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Disable macOS native full-screen behavior and tabbing for all windows of this app.
        // This removes full-screen and tab-related options completely.
        NotificationCenter.default.addObserver(forName: NSWindow.didBecomeKeyNotification, object: nil, queue: .main) { notification in
            if let window = notification.object as? NSWindow {
                window.collectionBehavior.remove(.fullScreenPrimary)
                window.collectionBehavior.remove(.fullScreenAuxiliary)
                window.tabbingMode = .disallowed
                
                // Completely hide the zoom (green) button from the title bar
                window.standardWindowButton(.zoomButton)?.isHidden = true
            }
        }

        // Setup reactive KVO observation on mainMenu.
        // SwiftUI continuously resets and rebuilds the menu bar. By observing changes to NSApp.mainMenu,
        // we can guarantee that the "View" menu is instantly and silently removed whenever it gets recreated.
        mainMenuObservation = NSApp.observe(\.mainMenu, options: .new) { [weak self] _, _ in
            self?.removeViewMenu()
        }

        // Run once initially to clean up
        removeViewMenu()
    }

    private func removeViewMenu() {
        if let menu = NSApp.mainMenu?.item(withTitle: "View") {
            NSApp.mainMenu?.removeItem(menu)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}

@main
struct DefaultApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Window("DefaultApp", id: "main") {
            ContentView()
        }
        .defaultSize(width: 900, height: 600)
        .windowStyle(.hiddenTitleBar)
        .commandsRemoved() // Removes all standard system menu bar menus (File, Edit, View, Window, Help)
        .commands {
            // Replace the default standard system "About" option in the Application Menu
            CommandGroup(replacing: .appInfo) {
                Button("关于 DefaultApp") {
                    NotificationCenter.default.post(name: NSNotification.Name("ShowInfo"), object: nil)
                }
            }
            
            // Explicitly replace and disable sidebar commands to prevent the "View" menu from being automatically recreated by NavigationSplitView
            CommandGroup(replacing: .sidebar) {
                EmptyView()
            }
        }
    }
}
