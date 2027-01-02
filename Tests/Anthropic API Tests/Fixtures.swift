#if Routines
    import Byte

    func text(_ bytes: [Byte]?) -> String {
        String(decoding: bytes ?? [], as: UTF8.self)
    }
#endif
