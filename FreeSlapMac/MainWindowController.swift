import AppKit

class MainWindowController: NSWindowController, NSWindowDelegate {

    weak var appDelegate: AppDelegate?

    private var statusLabel: NSTextField?
    private var accelLabel: NSTextField?
    private var liveLabel: NSTextField?
    private var packLabel: NSTextField?
    private var packCardButtons: [NSButton] = []
    private var slapOverlayView: NSView?
    private var lastLiveUpdate: Date = .distantPast

    // MARK: - Factory

    static func create(appDelegate: AppDelegate) -> MainWindowController {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 520),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "FreeSlapMac"
        window.center()
        window.isReleasedWhenClosed = false
        window.titlebarAppearsTransparent = true
        window.backgroundColor = NSColor(red: 0.07, green: 0.07, blue: 0.1, alpha: 1)

        let wc = MainWindowController(window: window)
        wc.appDelegate = appDelegate
        window.delegate = wc
        wc.buildUI(in: window)
        return wc
    }

    // MARK: - UI

    private func buildUI(in window: NSWindow) {
        let bgColor = NSColor(red: 0.07, green: 0.07, blue: 0.1, alpha: 1)
        let root = NSView()
        root.wantsLayer = true
        root.layer?.backgroundColor = bgColor.cgColor

        // Header
        let emoji = NSTextField(labelWithString: "👋")
        emoji.font = .systemFont(ofSize: 48)
        emoji.alignment = .center
        emoji.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(emoji)

        let titleLbl = NSTextField(labelWithString: "FreeSlapMac")
        titleLbl.font = .boldSystemFont(ofSize: 22)
        titleLbl.textColor = .white
        titleLbl.alignment = .center
        titleLbl.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(titleLbl)

        // Accel status
        let accel = NSTextField(labelWithString: "⏳ Accelerometer başlatılıyor...")
        accel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        accel.textColor = NSColor.white.withAlphaComponent(0.5)
        accel.alignment = .center
        accel.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(accel)
        self.accelLabel = accel

        // Status label
        let stat = NSTextField(labelWithString: "🟢  Bekliyor...")
        stat.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        stat.textColor = NSColor.white.withAlphaComponent(0.85)
        stat.alignment = .center
        stat.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stat)
        self.statusLabel = stat

        // Pack grid (3 columns)
        let packGrid = buildPackGrid()
        packGrid.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(packGrid)

        // Live data
        let live = NSTextField(labelWithString: "x:0.00 y:0.00 z:0.00 | 0.00g")
        live.font = .monospacedSystemFont(ofSize: 9, weight: .regular)
        live.textColor = NSColor.white.withAlphaComponent(0.3)
        live.alignment = .center
        live.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(live)
        self.liveLabel = live

        // Hint
        let hint = NSTextField(labelWithString: "Kapat → menu bar'a saklar  ·  👋 ile tekrar aç")
        hint.font = .systemFont(ofSize: 9)
        hint.textColor = NSColor.white.withAlphaComponent(0.2)
        hint.alignment = .center
        hint.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(hint)

        NSLayoutConstraint.activate([
            emoji.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            emoji.topAnchor.constraint(equalTo: root.topAnchor, constant: 48),

            titleLbl.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            titleLbl.topAnchor.constraint(equalTo: emoji.bottomAnchor, constant: 4),

            accel.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            accel.topAnchor.constraint(equalTo: titleLbl.bottomAnchor, constant: 6),

            stat.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            stat.topAnchor.constraint(equalTo: accel.bottomAnchor, constant: 4),

            packGrid.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 20),
            packGrid.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -20),
            packGrid.topAnchor.constraint(equalTo: stat.bottomAnchor, constant: 16),

            live.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            live.topAnchor.constraint(equalTo: packGrid.bottomAnchor, constant: 8),

            hint.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            hint.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -14),
        ])

        window.contentView = root
    }

    private func buildPackGrid() -> NSView {
        let container = NSView()
        container.translatesAutoresizingMaskIntoConstraints = false

        let packs = SoundPlayer.availablePacks
        let cols = 3
        let rows = Int(ceil(Double(packs.count) / Double(cols)))
        let cellW: CGFloat = 130
        let cellH: CGFloat = 68
        let gap: CGFloat = 10
        let totalW = CGFloat(cols) * cellW + CGFloat(cols - 1) * gap
        let totalH = CGFloat(rows) * cellH + CGFloat(rows - 1) * gap

        container.widthAnchor.constraint(equalToConstant: totalW).isActive = true
        container.heightAnchor.constraint(equalToConstant: totalH).isActive = true

        packCardButtons.removeAll()

        for (i, pack) in packs.enumerated() {
            let row = i / cols
            let col = i % cols
            let x = CGFloat(col) * (cellW + gap)
            let y = totalH - CGFloat(row + 1) * cellH - CGFloat(row) * gap

            let card = makePackCard(pack: pack, index: i, frame: NSRect(x: x, y: y, width: cellW, height: cellH))
            container.addSubview(card)
            packCardButtons.append(card)
        }

        highlightSelected()
        return container
    }

    private func makePackCard(pack: SoundPlayer.Pack, index: Int, frame: NSRect) -> NSButton {
        let btn = NSButton(frame: frame)
        btn.bezelStyle = .regularSquare
        btn.isBordered = false
        btn.wantsLayer = true
        btn.layer?.cornerRadius = 10
        btn.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.06).cgColor
        btn.layer?.borderWidth = 1.5
        btn.layer?.borderColor = NSColor.white.withAlphaComponent(0.1).cgColor
        btn.tag = index
        btn.target = self
        btn.action = #selector(selectPack(_:))

        // Emoji label
        let emojiLbl = NSTextField(labelWithString: pack.emoji)
        emojiLbl.font = .systemFont(ofSize: 24)
        emojiLbl.alignment = .center
        emojiLbl.frame = NSRect(x: 0, y: frame.height / 2 - 2, width: frame.width, height: 30)
        emojiLbl.autoresizingMask = []
        btn.addSubview(emojiLbl)

        // Name label
        let nameLbl = NSTextField(labelWithString: pack.name)
        nameLbl.font = .boldSystemFont(ofSize: 11)
        nameLbl.textColor = .white
        nameLbl.alignment = .center
        nameLbl.frame = NSRect(x: 4, y: 10, width: frame.width - 8, height: 16)
        nameLbl.autoresizingMask = []
        btn.addSubview(nameLbl)

        // Hover tracking
        let area = NSTrackingArea(rect: btn.bounds, options: [.mouseEnteredAndExited, .activeAlways], owner: btn, userInfo: ["index": index])
        btn.addTrackingArea(area)

        return btn
    }

    private func highlightSelected() {
        let sel = appDelegate?.soundPlayer.currentPackIndex ?? 0
        for btn in packCardButtons {
            let isSelected = btn.tag == sel
            btn.layer?.backgroundColor = isSelected
                ? NSColor(red: 0.9, green: 0.2, blue: 0.3, alpha: 0.35).cgColor
                : NSColor.white.withAlphaComponent(0.06).cgColor
            btn.layer?.borderColor = isSelected
                ? NSColor(red: 1, green: 0.3, blue: 0.4, alpha: 0.8).cgColor
                : NSColor.white.withAlphaComponent(0.1).cgColor
        }
    }

    // MARK: - Actions

    @objc private func selectPack(_ sender: NSButton) {
        appDelegate?.soundPlayer.currentPackIndex = sender.tag
        highlightSelected()
        // Preview sound
        appDelegate?.soundPlayer.playRandom()
        showSlapOverlay()
    }

    @objc private func testSound() {
        appDelegate?.soundPlayer.playRandom()
        flashSlap()
    }

    // MARK: - Public

    func updatePackLabel() {
        highlightSelected()
    }

    func updateAccelStatus(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.accelLabel?.stringValue = message
        }
    }

    func updateLiveData(x: Double, y: Double, z: Double) {
        let now = Date()
        guard now.timeIntervalSince(lastLiveUpdate) >= 0.1 else { return }
        lastLiveUpdate = now
        let mag = sqrt(x*x + y*y + z*z)
        liveLabel?.stringValue = String(format: "x:%.2f y:%.2f z:%.2f  |  %.2fg", x, y, z, mag)
    }

    func flashSlap() {
        DispatchQueue.main.async { [weak self] in
            self?.statusLabel?.stringValue = "💥  Slap algılandı!"
            self?.showSlapOverlay()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                self?.statusLabel?.stringValue = "🟢  Bekliyor..."
            }
        }
    }

    // MARK: - Overlay

    private func showSlapOverlay() {
        guard let contentView = window?.contentView else { return }
        slapOverlayView?.removeFromSuperview()

        let overlay = NSView()
        overlay.wantsLayer = true
        overlay.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.75).cgColor
        overlay.layer?.cornerRadius = 24
        overlay.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(overlay)

        let label = NSTextField(labelWithString: "💥")
        label.font = .systemFont(ofSize: 72)
        label.alignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        overlay.addSubview(label)

        NSLayoutConstraint.activate([
            overlay.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            overlay.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            overlay.widthAnchor.constraint(equalToConstant: 160),
            overlay.heightAnchor.constraint(equalToConstant: 160),
            label.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
        ])

        self.slapOverlayView = overlay

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self, weak overlay] in
            guard let overlay = overlay else { return }
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.25
                overlay.animator().alphaValue = 0
            }) {
                overlay.removeFromSuperview()
                if self?.slapOverlayView === overlay { self?.slapOverlayView = nil }
            }
        }
    }

    // MARK: - NSWindowDelegate

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        return false
    }

    func showWindow() {
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
