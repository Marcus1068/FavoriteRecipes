import Foundation
import Testing
@testable import FavoriteRecipes

/// One recorded start of a timer: which timer, its title and when it ends.
struct TimerStartCall {
    let id: UUID
    let title: String
    let endDate: Date
}

/// One recorded change of a running timer's Live Activity.
struct TimerUpdateCall {
    let id: UUID
    let endDate: Date
    let isFinished: Bool
}

final class FakeNotifier: TimerNotifying {
    private(set) var scheduled: [TimerStartCall] = []
    private(set) var cancelled: [UUID] = []

    func schedule(id: UUID, title: String, endDate: Date) async {
        scheduled.append(TimerStartCall(id: id, title: title, endDate: endDate))
    }

    func cancel(id: UUID) async {
        cancelled.append(id)
    }
}

/// A clock the tests can move forward.
final class TestClock {
    var date: Date
    init(_ date: Date) { self.date = date }
}

@MainActor
struct TimerCenterTests {
    private let start = Date(timeIntervalSinceReferenceDate: 100_000)

    /// A center whose timers never finish by themselves unless `finishImmediately` is set.
    private func makeCenter(
        notifier: FakeNotifier, clock: TestClock? = nil, finishImmediately: Bool = false
    ) -> TimerCenter {
        let clock = clock ?? TestClock(start)
        return TimerCenter(
            notifier: notifier,
            now: { clock.date },
            wait: { _ in
                if !finishImmediately { try? await Task.sleep(for: .seconds(3_600)) }
            }
        )
    }

    @Test func startsATimerAndSchedulesTheNotification() async {
        let notifier = FakeNotifier()
        let center = makeCenter(notifier: notifier)
        let timer = center.start(seconds: 600, title: "Risotto · 10 min")
        #expect(await eventually { notifier.scheduled.count == 1 })

        #expect(center.timers == [timer])
        #expect(timer.endDate == start.addingTimeInterval(600))
        #expect(!center.isFinished(timer))
        let scheduled = notifier.scheduled
        #expect(scheduled.count == 1)
        #expect(scheduled.first?.id == timer.id)
        #expect(scheduled.first?.endDate == timer.endDate)
    }

    @Test func removingATimerCancelsItsNotification() async {
        let notifier = FakeNotifier()
        let center = makeCenter(notifier: notifier)
        let timer = center.start(seconds: 60, title: "x")
        center.remove(timer)

        #expect(center.timers.isEmpty)
        #expect(!center.hasTimers)
        #expect(await eventually { notifier.cancelled == [timer.id] })
    }

    @Test func aTimerFinishesWhenItsTimeIsUp() async {
        let center = makeCenter(notifier: FakeNotifier(), finishImmediately: true)
        let timer = center.start(seconds: 5, title: "x")
        #expect(await eventually { center.isFinished(timer) })
        #expect(center.timers.count == 1, "Finished timers stay until dismissed")
    }

    @Test func addingAMinuteExtendsAndRestartsAFinishedTimer() async {
        let notifier = FakeNotifier()
        let clock = TestClock(start)
        let center = makeCenter(notifier: notifier, clock: clock, finishImmediately: true)
        let timer = center.start(seconds: 5, title: "x")
        #expect(await eventually { center.isFinished(timer) })

        // Ten seconds pass; the extra minute counts from now, not from the old end.
        clock.date = start.addingTimeInterval(10)
        center.addMinute(to: timer)
        #expect(center.timers.first?.endDate == start.addingTimeInterval(70))
        #expect(await eventually { notifier.scheduled.count >= 2 })
    }

    @Test func addingAMinuteToARunningTimerKeepsItsRemainingTime() async {
        let center = makeCenter(notifier: FakeNotifier())
        let timer = center.start(seconds: 300, title: "x")
        center.addMinute(to: timer)
        #expect(center.timers.first?.endDate == start.addingTimeInterval(360))
    }

    @Test func severalTimersRunSideBySide() async {
        let center = makeCenter(notifier: FakeNotifier())
        let first = center.start(seconds: 60, title: "a")
        let second = center.start(seconds: 120, title: "b")
        center.remove(first)
        #expect(center.timers == [second])
    }

    @Test func startingTheSameTimerTwiceKeepsOne() async {
        let center = makeCenter(notifier: FakeNotifier())
        let first = center.start(seconds: 600, title: "Risotto · 10 min")
        let again = center.start(seconds: 600, title: "Risotto · 10 min")
        #expect(again == first)
        #expect(center.timers.count == 1)
        #expect(center.runningTimer(titled: "Risotto · 10 min") == first)
    }

    @Test func aFinishedTimerCanBeStartedAgain() async {
        let center = makeCenter(notifier: FakeNotifier(), finishImmediately: true)
        let first = center.start(seconds: 5, title: "x")
        #expect(await eventually { center.isFinished(first) })
        #expect(center.runningTimer(titled: "x") == nil)
        let second = center.start(seconds: 5, title: "x")
        #expect(second.id != first.id)
    }

    @Test func unknownTimersAreIgnored() async {
        let center = makeCenter(notifier: FakeNotifier())
        let other = CookingTimer(id: UUID(), title: "z", endDate: start)
        center.addMinute(to: other)
        center.remove(other)
        #expect(center.timers.isEmpty)
    }
}

@MainActor
struct CookingModelNameTests {
    @Test func modelKnowsTheRecipeName() {
        let recipe = Recipe(name: "Risotto")
        #expect(CookingModel(recipe: recipe).recipeName == "Risotto")
    }
}

final class FakeActivities: TimerActivityManaging {
    private(set) var started: [TimerStartCall] = []
    private(set) var updated: [TimerUpdateCall] = []
    private(set) var ended: [UUID] = []

    private(set) var orphanCleanups = 0

    func endOrphans() async { orphanCleanups += 1 }
    func start(id: UUID, title: String, endDate: Date) async {
        started.append(TimerStartCall(id: id, title: title, endDate: endDate))
    }
    func update(id: UUID, endDate: Date, isFinished: Bool) async {
        updated.append(TimerUpdateCall(id: id, endDate: endDate, isFinished: isFinished))
    }
    func end(id: UUID) async { ended.append(id) }
}

@MainActor
struct TimerLiveActivityTests {
    private let start = Date(timeIntervalSinceReferenceDate: 100_000)

    private func makeCenter(
        _ activities: FakeActivities, finishImmediately: Bool = false, clock: TestClock? = nil
    ) -> TimerCenter {
        let clock = clock ?? TestClock(start)
        return TimerCenter(
            notifier: FakeNotifier(),
            activities: activities,
            now: { clock.date },
            wait: { _ in
                if !finishImmediately { try? await Task.sleep(for: .seconds(3_600)) }
            }
        )
    }

    @Test func startingATimerStartsALiveActivity() async {
        let activities = FakeActivities()
        let center = makeCenter(activities)
        let timer = center.start(seconds: 600, title: "Risotto · 10 min")
        #expect(await eventually { activities.started.count == 1 })
        #expect(activities.started.first?.id == timer.id)
        #expect(activities.started.first?.title == "Risotto · 10 min")
        #expect(activities.started.first?.endDate == start.addingTimeInterval(600))
        #expect(activities.updated.isEmpty)
    }

    @Test func addingAMinuteUpdatesTheActivityInsteadOfStartingAnother() async {
        let activities = FakeActivities()
        let center = makeCenter(activities)
        let timer = center.start(seconds: 300, title: "x")
        #expect(await eventually { activities.started.count == 1 })
        center.addMinute(to: timer)
        #expect(await eventually { activities.updated.count == 1 })
        #expect(activities.started.count == 1)
        #expect(activities.updated.first?.endDate == start.addingTimeInterval(360))
        #expect(activities.updated.first?.isFinished == false)
    }

    @Test func aFinishedTimerMarksTheActivityFinished() async {
        let activities = FakeActivities()
        let center = makeCenter(activities, finishImmediately: true)
        let timer = center.start(seconds: 5, title: "x")
        #expect(await eventually { center.isFinished(timer) })
        #expect(await eventually { activities.updated.contains { $0.id == timer.id && $0.isFinished } })
    }

    @Test func extendingAFinishedTimerRestartsTheCountdown() async {
        let activities = FakeActivities()
        let clock = TestClock(start)
        let center = makeCenter(activities, finishImmediately: true, clock: clock)
        let timer = center.start(seconds: 5, title: "x")
        #expect(await eventually { center.isFinished(timer) && activities.started.count == 1 })
        clock.date = start.addingTimeInterval(10)
        center.addMinute(to: timer)
        #expect(await eventually {
            activities.updated.contains { !$0.isFinished && $0.endDate == start.addingTimeInterval(70) }
        })
        #expect(activities.started.count == 1)
    }

    @Test func stoppingATimerEndsItsActivity() async {
        let activities = FakeActivities()
        let center = makeCenter(activities)
        let timer = center.start(seconds: 60, title: "x")
        #expect(await eventually { activities.started.count == 1 })
        center.remove(timer)
        #expect(await eventually { activities.ended == [timer.id] })
    }

    @Test func eachTimerGetsItsOwnActivity() async {
        let activities = FakeActivities()
        let center = makeCenter(activities)
        let first = center.start(seconds: 60, title: "a")
        let second = center.start(seconds: 120, title: "b")
        #expect(await eventually { Set(activities.started.map(\.id)) == [first.id, second.id] })
        center.remove(first)
        #expect(await eventually { activities.ended == [first.id] })
    }

    @Test func leftoverActivitiesAreCleanedUpOnLaunch() async {
        let activities = FakeActivities()
        let center = makeCenter(activities)
        center.cleanUpLeftoverActivities()
        #expect(await eventually { activities.orphanCleanups == 1 })
        #expect(activities.started.isEmpty)
    }
}
