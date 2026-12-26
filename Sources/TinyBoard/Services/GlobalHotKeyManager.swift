import Carbon.HIToolbox
import Foundation

@MainActor
public final class GlobalHotKeyManager {
    private var hotKeyRefs: [HotKeyAction: EventHotKeyRef] = [:]
    private var eventHandlerRef: EventHandlerRef?
    private var actionHandler: ((HotKeyAction) -> Void)?

    // Fixed four-char signature 'TNBD'
    private static let signature: OSType = 0x544E_4244

    public init() {}

    deinit {
        // Note: unregisterAll() is called explicitly before shutdown from MainActor.
    }

    public func start(handler: @escaping (HotKeyAction) -> Void) {
        actionHandler = handler
        guard eventHandlerRef == nil else { return }

        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        let callback: EventHandlerUPP = { _, event, userData in
            guard let event, let userData else {
                return OSStatus(eventNotHandledErr)
            }
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            guard status == noErr, hotKeyID.signature == GlobalHotKeyManager.signature else {
                return OSStatus(eventNotHandledErr)
            }
            let rawID = hotKeyID.id
            let manager = Unmanaged<GlobalHotKeyManager>.fromOpaque(userData).takeUnretainedValue()
            Task { @MainActor in
                if let action = HotKeyAction.allCases.first(where: { $0.carbonID == rawID }) {
                    manager.actionHandler?(action)
                }
            }
            return noErr
        }

        InstallEventHandler(
            GetApplicationEventTarget(),
            callback,
            1,
            &eventType,
            selfPtr,
            &eventHandlerRef
        )
    }

    public func apply(shortcuts: [HotKeyAction: KeyCombo]) {
        unregisterHotKeys()
        for (action, combo) in shortcuts where !combo.isEmpty && combo.hasRequiredModifier {
            register(action: action, combo: combo)
        }
    }

    private func register(action: HotKeyAction, combo: KeyCombo) {
        var hotKeyRef: EventHotKeyRef?
        let id = EventHotKeyID(signature: Self.signature, id: action.carbonID)
        let status = RegisterEventHotKey(
            combo.keyCode,
            combo.carbonModifiers,
            id,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        if status == noErr, let hotKeyRef {
            hotKeyRefs[action] = hotKeyRef
        }
    }

    public func unregisterHotKeys() {
        for (_, ref) in hotKeyRefs {
            UnregisterEventHotKey(ref)
        }
        hotKeyRefs.removeAll()
    }

    public func stop() {
        unregisterHotKeys()
        if let handler = eventHandlerRef {
            RemoveEventHandler(handler)
            eventHandlerRef = nil
        }
        actionHandler = nil
    }
}
