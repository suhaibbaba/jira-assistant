import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private static let buttons: [NSWindow.ButtonType] = [
    .closeButton, .miniaturizeButton, .zoomButton,
  ]

  /// How far the window buttons move in from the corner, so that they sit
  /// inside the sidebar, which floats 8 points from the window's edge.
  private static let buttonInset = NSPoint(x: 12, y: 5)
  private static let dragStripHeight: CGFloat = 44
  private var dragStart: NSEvent?
  private var buttonOrigins: [NSWindow.ButtonType: NSPoint] = [:]

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    // The page draws the whole window; only the native buttons stay.
    titleVisibility = .hidden
    titlebarAppearsTransparent = true
    styleMask.insert(.fullSizeContentView)

    center()
    // Opens where it was left, in the size it had.
    setFrameAutosaveName("MainWindow")

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()

    titleBarChanged()
    // macOS puts them back whenever it lays out the title bar.
    for type in Self.buttons {
      guard let button = standardWindowButton(type) else { continue }
      button.postsFrameChangedNotifications = true
      NotificationCenter.default.addObserver(
        self, selector: #selector(titleBarChanged),
        name: NSView.frameDidChangeNotification, object: button)
    }
    // Also after full screen, which macOS can call off without a word.
    for name in [NSWindow.didExitFullScreenNotification, NSWindow.didUpdateNotification] {
      NotificationCenter.default.addObserver(
        self, selector: #selector(placeWindowButtons), name: name, object: self)
    }
  }

  /// The page covers the title bar, so dragging its top strip moves the window
  /// from here. A click there still reaches the buttons on the page.
  override func sendEvent(_ event: NSEvent) {
    switch event.type {
    case .leftMouseDown:
      let inStrip = event.locationInWindow.y > frame.height - Self.dragStripHeight
      dragStart = inStrip && !styleMask.contains(.fullScreen) ? event : nil
    case .leftMouseDragged:
      guard let start = dragStart else { break }
      let from = start.locationInWindow
      let to = event.locationInWindow
      if hypot(to.x - from.x, to.y - from.y) < 4 { return }
      dragStart = nil
      // The page never hears about the end of the drag, so let go of it now,
      // outside the window where it can't count as a click.
      if let up = NSEvent.mouseEvent(
        with: .leftMouseUp, location: NSPoint(x: -100, y: -100), modifierFlags: [],
        timestamp: event.timestamp, windowNumber: windowNumber, context: nil,
        eventNumber: event.eventNumber, clickCount: 1, pressure: 0)
      {
        contentViewController?.mouseUp(with: up)
      }
      performDrag(with: start)
      return
    case .leftMouseUp:
      dragStart = nil
    default:
      break
    }
    super.sendEvent(event)
  }

  /// Once now, so nothing flickers, and once after macOS is done: it can still
  /// move a button later in the same layout pass.
  @objc private func titleBarChanged() {
    placeWindowButtons()
    DispatchQueue.main.async { [weak self] in self?.placeWindowButtons() }
  }

  @objc private func placeWindowButtons() {
    if styleMask.contains(.fullScreen) { return }
    for type in Self.buttons {
      guard let button = standardWindowButton(type) else { continue }
      let origin = buttonOrigins[type] ?? button.frame.origin
      buttonOrigins[type] = origin
      let place = NSPoint(x: origin.x + Self.buttonInset.x, y: origin.y - Self.buttonInset.y)
      if button.frame.origin != place { button.setFrameOrigin(place) }
    }
  }
}
