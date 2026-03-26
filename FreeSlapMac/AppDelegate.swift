import AppKit
import AVFoundation

class AppDelegate: NSObject, NSApplicationDelegate {

    var statusItem: NSStatusItem!
    var isEnabled = true
    var mainWindowController: MainWindowController?

    let accelerometerManager = AccelerometerManager()
    let slapDetector = SlapDetector()
    let soundPlayer = SoundPlayer()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        soundPlayer.preload()

        // Open the main window on launch
        let wc = MainWindowController.create(appDelegate: self)
        mainWindowController = wc
        wc.showWindow()

        accelerometerManager.onStatus = { [weak wc] msg in
            wc?.updateAccelStatus(msg)
        }

        accelerometerManager.onData = { [weak self] x, y, z in
            self?.slapDetector.process(x: x, y: y, z: z)
            self?.mainWindowController?.updateLiveData(x: x, y: y, z: z)
        }

        slapDetector.onSlap = { [weak self] in
            guard self?.isEnabled == true else { return }
            self?.soundPlayer.playRandom()
            DispatchQueue.main.async {
                self?.flashMenuIcon()
                self?.mainWindowController?.flashSlap()
            }
        }

        accelerometerManager.start()
    }

    // MARK: - Status Item

    func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        updateMenuIcon()
        buildMenu()
    }

    func updateMenuIcon() {
        if let button = statusItem.button {
            button.title = isEnabled ? "👋" : "🤚"
            button.toolTip = "FreeSlapMac"
        }
    }

    func flashMenuIcon() {
        guard let button = statusItem.button else { return }
        button.title = "💥"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.updateMenuIcon()
        }
    }

    func buildMenu() {
        let menu = NSMenu()

        // Title
        let titleItem = NSMenuItem(title: "FreeSlapMac", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        let attr = NSAttributedString(string: "FreeSlapMac", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 13)
        ])
        titleItem.attributedTitle = attr
        menu.addItem(titleItem)
        menu.addItem(.separator())

        // Show window
        let showItem = NSMenuItem(title: "Open FreeSlapMac", action: #selector(showMainWindow), keyEquivalent: "")
        showItem.target = self
        menu.addItem(showItem)

        menu.addItem(.separator())

        // Enable/Disable toggle
        let toggleItem = NSMenuItem(title: isEnabled ? "✓  Enabled" : "   Disabled",
                                    action: #selector(toggleEnabled), keyEquivalent: "")
        toggleItem.target = self
        toggleItem.tag = 1
        menu.addItem(toggleItem)

        menu.addItem(.separator())

        // Sensitivity submenu
        let sensitivityParent = NSMenuItem(title: "Sensitivity", action: nil, keyEquivalent: "")
        let sensitivityMenu = NSMenu()

        for preset in SlapDetector.Sensitivity.allCases {
            let item = NSMenuItem(title: preset.label, action: #selector(setSensitivity(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = preset
            item.state = (preset == slapDetector.sensitivity) ? .on : .off
            sensitivityMenu.addItem(item)
        }
        sensitivityParent.submenu = sensitivityMenu
        menu.addItem(sensitivityParent)

        menu.addItem(.separator())

        // Sound Pack submenu
        let packParent = NSMenuItem(title: "Sound Pack", action: nil, keyEquivalent: "")
        let packMenu = NSMenu()
        for (i, pack) in SoundPlayer.availablePacks.enumerated() {
            let item = NSMenuItem(title: "\(pack.emoji)  \(pack.name)", action: #selector(setSoundPack(_:)), keyEquivalent: "")
            item.target = self
            item.tag = i
            item.state = (i == soundPlayer.currentPackIndex) ? .on : .off
            packMenu.addItem(item)
        }
        packParent.submenu = packMenu
        menu.addItem(packParent)

        menu.addItem(.separator())

        // About
        let aboutItem = NSMenuItem(title: "About FreeSlapMac", action: #selector(showAbout), keyEquivalent: "")
        aboutItem.target = self
        menu.addItem(aboutItem)

        // Quit
        let quitItem = NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc func showMainWindow() {
        mainWindowController?.showWindow()
    }

    @objc func toggleEnabled() {
        isEnabled.toggle()
        updateMenuIcon()
        buildMenu()
    }

    @objc func setSensitivity(_ sender: NSMenuItem) {
        guard let preset = sender.representedObject as? SlapDetector.Sensitivity else { return }
        slapDetector.sensitivity = preset
        buildMenu()
    }

    @objc func setSoundPack(_ sender: NSMenuItem) {
        soundPlayer.currentPackIndex = sender.tag
        mainWindowController?.updatePackLabel()
        buildMenu()
    }

    @objc func showAbout() {
        NSApplication.shared.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "FreeSlapMac"
        alert.informativeText = "Slap your MacBook. It talks back.\nFree & open source clone of SlapMac.\n\nUses the built-in accelerometer to detect impacts and plays reaction sounds."
        alert.icon = NSImage(systemSymbolName: "hand.raised.fill", accessibilityDescription: nil)
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}
