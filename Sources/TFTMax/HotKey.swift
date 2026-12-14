import Carbon.HIToolbox

/// Raccourcis globaux ⌃⌥ + touche (Carbon : aucune autorisation d'accessibilité nécessaire).
final class HotKey {
    private var ref: EventHotKeyRef?
    private static var actions: [UInt32: () -> Void] = [:]
    private static var handlerInstalled = false

    /// `keyCode` : par ex. `kVK_ANSI_T`. `id` : unique par raccourci.
    init(keyCode: Int, id: UInt32, action: @escaping () -> Void) {
        HotKey.installHandler()
        HotKey.actions[id] = action
        let hk = EventHotKeyID(signature: OSType(0x5446_4D58) /* 'TFMX' */, id: id)
        RegisterEventHotKey(UInt32(keyCode), UInt32(controlKey | optionKey), hk,
                            GetApplicationEventTarget(), 0, &ref)
    }

    private static func installHandler() {
        guard !handlerInstalled else { return }
        handlerInstalled = true
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
            var hk = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &hk)
            let id = hk.id
            DispatchQueue.main.async { HotKey.actions[id]?() }
            return noErr
        }, 1, &spec, nil, nil)
    }

    deinit {
        if let ref { UnregisterEventHotKey(ref) }
    }
}
