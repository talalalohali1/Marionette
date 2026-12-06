// Copyright © 2026 Turing Software, LLC
// SPDX-License-Identifier: Apache-2.0

/// Touch samples for a stationary finger share a deadline. Keep one timer until that deadline changes.
@MainActor
final class GestureTimer {
    private(set) var pending: (deadline: Double, task: Task<Void, Never>)?

    func schedule(at deadline: Double?, clock: any AppClock, fire: @escaping @MainActor () -> Void) {
        guard deadline != pending?.deadline else { return }
        cancel()
        guard let deadline else { return }
        let task = Task { [weak self] in
            let wait = deadline - clock.uptime
            if wait > 0 { try? await clock.sleep(for: .seconds(wait)) }
            guard let self, !Task.isCancelled else { return }
            self.pending = nil
            fire()
        }
        pending = (deadline, task)
    }

    func cancel() {
        pending?.task.cancel()
        pending = nil
    }
}
