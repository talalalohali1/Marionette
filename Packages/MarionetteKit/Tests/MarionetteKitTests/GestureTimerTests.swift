// Copyright © 2026 Turing Software, LLC
// SPDX-License-Identifier: Apache-2.0

@testable import MarionetteKit
import Testing

@MainActor
@Suite struct GestureTimerTests {
    @Test func fortyEightSamplesOfOneHoldKeepTheSameTask() throws {
        let clock = SystemClock()
        let deadline = clock.uptime + 0.45
        let timer = GestureTimer()
        defer { timer.cancel() }
        var tasks = Set<Task<Void, Never>>()
        for _ in 0..<48 {
            timer.schedule(at: deadline, clock: clock) {}
            tasks.insert(try #require(timer.pending?.task))
        }
        #expect(tasks.count == 1)
    }

    @Test func changingTheDeadlineCancelsTheOldTaskAndOnlyFiresTheNewOne() async throws {
        let clock = SystemClock()
        let timer = GestureTimer()
        var fired = [Int]()
        timer.schedule(at: clock.uptime + 60, clock: clock) { fired.append(1) }
        let first = try #require(timer.pending?.task)
        timer.schedule(at: clock.uptime - 1, clock: clock) { fired.append(2) }
        let second = try #require(timer.pending?.task)
        #expect(first.isCancelled)
        await second.value
        await first.value
        #expect(fired == [2])
        #expect(timer.pending == nil)
    }

    @Test func liftingAFingerCancelsItsTimer() async throws {
        let clock = SystemClock()
        let timer = GestureTimer()
        var fired = false
        timer.schedule(at: clock.uptime + 60, clock: clock) { fired = true }
        let task = try #require(timer.pending?.task)
        timer.schedule(at: nil, clock: clock) { fired = true }
        await task.value
        #expect(task.isCancelled)
        #expect(!fired)
        #expect(timer.pending == nil)
    }
}
