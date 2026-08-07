#if compiler(<6.0)
public extension Sequence {
    func count(where predicate: (Element) throws -> Bool) rethrows -> Int {
        try self.reduce(into: 0) { count, element in
            if try predicate(element) {
                count += 1
            }
        }
    }
}
#endif
