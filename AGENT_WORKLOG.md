# HW4 Agent Worklog

I used Claude Code (Claude Opus 5.5) for this homework. For each material task
I record what I asked, how I reviewed the result, and what I accepted,
rejected or revised.

| Date | Tool/task | Student review and decisions | Evidence |
| --- | --- | --- | --- |
| 2026-12-04 | **Requirements analysis.** Claude Code (Claude Opus 5.5) reviewed `README.md`, `TASKS_AND_GRADES.md`, `SUBMISSION.md`, and the starter project. It mapped the assignment requirements to the expected app behavior and explained the implementation and verification process. | Instead of starting with code generation, I first asked the agent to explain the entire assignment in Ukrainian using simple language. We identified the all-or-nothing grading structure, exact accessibility identifiers, persistence requirements, launch scenarios, and the difference between base and bonus points. The agent also checked my development environment: Xcode 26.6 and an iPhone 17 simulator. Although the README specifies Xcode 26.3, the newer version was usable. This helped me understand which requirements were critical before making architectural decisions. | Requirements walkthrough; environment check |
| 2026-12-04 | **Architecture and persistence design.** Claude Code implemented the first foundation: `AppConfig`, `FavoritesStore`, launch reset handling in `SceneDelegate`, and 8 unit tests. | Before moving to the UI, I focused on how the app should behave across launches. I accepted file-based JSON persistence with atomic writes instead of `UserDefaults`. The reasoning was that UI tests may terminate the app immediately after an interaction, so I wanted persistence that explicitly writes the data to disk. We also established the service lifecycle: a new `FixtureCatService` per app launch, with `failFirst` enabled only for the `fail-first` scenario. The initial UI remained unchanged while the foundation was being tested. | `xcodebuild ... test`: 8 new unit tests, 1 starter unit test, and 1 starter UI test passed |
| 2026-12-04 | **Xcode project structure and documentation integration.** Claude Code explained how to add `PLAN.md`, `AGENT_WORKLOG.md`, and other Markdown files to the Xcode project navigator without including them in the app target. | My first attempt opened project settings instead of the expected menu. The agent clarified the correct workflow: File → Add Files to "Catinder" → Reference files in place, with no target membership. I performed the operation myself and asked the agent to review the project diff. We verified that only file references had been added and the documents were not copied into the application bundle. | `project.pbxproj` diff: only `PBXFileReference` entries, no target membership |
| 2026-12-04 | **Discovery screen implementation and state modeling.** Claude Code implemented `DiscoveryViewController` with loading, cat, and error states represented by a single `State` enum. It connected the screen through `SceneDelegate` and added 4 UI tests and 2 unit tests. | I asked to proceed with the first user-facing feature. During review, I identified an important difference between a button being disabled and a button being inaccessible to UI automation. The initial implementation disabled Next and Favorite during loading, but XCUITest still reported the controls as hittable. Since the grader explicitly checks hittability, I accepted the revised approach of hiding the controls when no cat is available. We also investigated a failing Retry test by comparing a unit test that triggered Retry programmatically with an actual simulator interaction. Both confirmed that the application logic returned Milo correctly. | Initial run: 2 UI tests failed. After the interaction fix: 4 UI tests and 2 unit tests passed. Simulator screenshots of the error state and Milo after Retry |
| 2026-12-04 | **UI test reliability investigation.** Claude Code repeated the Retry UI test 3 additional times and analyzed its execution report and screen recording. | I did not treat one successful test run as sufficient evidence of reliability. Two runs passed and one failed, so the initial claim that the test was stable was incorrect. We examined the recorded tap coordinates (201, 454), compared them with a successful manual interaction, and inspected individual video frames. The recording showed approximately 8 seconds of a white screen during launch, followed by an error screen that did not react to the tap. Afterward, the test passed 6 consecutive times. I kept the issue documented as a potential simulator-related risk instead of presenting it as fully resolved. The agent also added a screenshot to the wait helper to make future failures easier to diagnose. | Test report and synthesized event; screen recording frames; `-test-iterations 6 -run-tests-until-failure`: 6 passed |
| 2026-12-04 | **Favorites, navigation, and bonus feature implementation.** Claude Code implemented `FavoritesViewController`, `FavoriteCell`, the tab bar, and the complete breed filtering flow (`BreedFilter`, `BreedFilterStore`, three filter controls, and `breed.selection`). It added 9 more unit tests and 19 more UI tests. | I asked the agent to complete the remaining requirements and explain the implementation in detail. During review, I focused on whether the implementation matched the grader's expected interaction model. I accepted several important design decisions: each favorite row exposes a unique `favorite.<id>` identifier; removal uses the cat ID rather than the row index; favorites and the Saved title update through a store notification; and the active filter is persisted to a file. We also discussed an unspecified edge case: changing the breed filter while a request is loading. I accepted the approach of ignoring the outdated response and requesting a new cat using the latest filter. I then checked the actual Discovery and Favorites screens in the simulator. | Simulator screenshots of Discovery with breed filters and Favorites with Milo and its remove button; 17 unit tests passed |
| 2026-12-04 | **Full-suite verification and failure analysis.** Claude Code executed the complete test command from the README. | The first complete run passed 35 of 36 tests. The failing test was `testControlsSelectFiltersAndExposeSelection`: after tapping Tabby, the selection remained `all`. Instead of immediately changing the implementation, we inspected the test report and screen recording. The tap was correctly positioned at the center of the button (201, 145), but the recording showed no reaction. Other tests interacting with the same control passed, and a unit test verified the filter logic independently. I recorded this as an unresolved UI automation issue rather than assuming that the filter implementation was incorrect. | Full run: 35 passed, 1 failed; test report and recording frames |
| 2026-12-04 | **Root-cause investigation: simulator touch cancellation.** Claude Code added temporary touch-event logging to investigate why UI tests intermittently failed despite correct button coordinates. | I asked the agent to determine whether the problem came from my implementation or the test environment. The logs showed that the touch reached `cat.retry`, but iOS cancelled it through `_UISystemGestureGateGestureRecognizer` before the button action fired. We compared two iPhone 17 simulators: iOS 26.1 passed 5/5 attempts with normal touch completion, while iOS 26.5 failed only on the first attempt after boot and then passed 5 attempts. The evidence pointed to a simulator interaction issue rather than an application logic bug. I accepted this conclusion provisionally and asked the agent to remove the temporary debugging code afterward. | Touch logs: `phase=4` (cancelled) on iOS 26.5; `phase=3` (ended) and `RETRY tapped` on iOS 26.1; iteration results |
| 2026-12-04 | **Crash diagnosis and concurrency-related fix.** Claude Code analyzed a recurring macOS "Catinder unexpectedly quit" dialog and inspected the corresponding crash report. | I initially reported the crash dialog without knowing whether it came from normal app usage or automated testing. The agent traced it to a unit test running on the iPhone 17 simulator with iOS 26.1. The crash occurred when `BreedFilterStore` was destroyed, inside `swift_task_deinitOnExecutorMainActorBackDeploy`, with the error `pointer being freed was not allocated`. We connected this to default main actor isolation, the iOS 18 minimum deployment target, and the simulator runtime. I accepted the change to make both stores `nonisolated final class`. A previous attempt to change the test fixtures to computed `milo`, `luna`, and `leo` properties did not resolve the issue, so that change was reverted. | `.ips` crash report and stack trace; 17 unit tests passed on iOS 26.1 without a crash |
| 2026-12-04 | **Post-fix regression testing and resource investigation.** Claude Code reran the complete README test command after the `nonisolated` change. | The run again passed 35 of 36 tests, including all 17 unit tests. This time `testRemoveThenSaveAgainAppendsToEnd` failed when tapping Luna's trash button at (342, 264). The failure showed that the lost-touch problem was not limited to the first interaction after simulator startup. We investigated the host environment and found approximately 60 MB of free memory and a system load average of 13–18. I documented the possibility that resource pressure contributes to intermittent simulator failures. The next verification step is to run the suite in CI rather than treating a single local run as definitive. | Full run: 35 passed, 1 failed; recording frames; `vm_stat` and `uptime` output |
| 2026-12-04 | **CI verification.** I pushed the commit to GitHub and the provided workflow ran the README test command on a clean runner. | All 36 tests passed in CI: 17 unit tests and 19 UI tests. This includes the UI tests that sometimes lost a tap locally, so I accepted the conclusion that the local failures came from the overloaded simulator and not from the app logic. I added the CI link to the final review. | CI run 47403565791: `** TEST SUCCEEDED **`, 36/36 passed |

## Final review

### 1. AI usage and responsibility

I used Claude Code (Claude Opus 5.5) as an AI development partner for the entire assignment. Its role included:

- **Requirements analysis:** breaking down the assignment, identifying grading-critical requirements, and explaining the expected behavior.
- **Architecture and implementation:** proposing and implementing application components, state management, persistence, navigation, and breed filtering.
- **Test engineering:** creating unit and UI tests, executing test suites, and checking behavior against the requirements.
- **Debugging and diagnostics:** analyzing test reports, screen recordings, simulator touch events, crash reports, and system resource usage.
- **Code review and documentation:** explaining implementation decisions, reviewing project changes, cleaning up code, and maintaining the development plan and worklog.

Claude Code created and modified application files directly in my project. I did not blindly accept its output: I reviewed the generated code, asked for explanations, checked the diffs, evaluated alternative solutions, and used test results and simulator behavior to decide whether a change was acceptable. I also performed project-file integration steps myself.

### 2. Important decisions and revisions

**Accepted decisions:**

- JSON file persistence with atomic writes for favorites and breed selection.
- A new fixture service instance per application launch, with scenario-specific `failFirst` configuration.
- A single state enum for Discovery screen states.
- Unique accessibility identifiers based on cat IDs rather than list positions.
- Notification-based updates for favorites and the Saved title.
- Ignoring outdated requests when the active breed filter changes during loading.
- `nonisolated final class` for both stores to resolve the observed simulator crash.

**Revised or rejected approaches:**

- Replaced disabled-only controls with hidden controls during loading after discovering that XCUITest still considered the disabled buttons hittable.
- Corrected the initial claim that the Retry UI test was stable after observing an intermittent failure.
- Reverted the computed `milo`, `luna`, and `leo` test-data change because it did not resolve the crash.
- Kept intermittent UI test failures documented instead of changing working application logic without evidence that it was the cause.

### 3. Final local verification

Exact command from the README:

```bash
xcodebuild -project Catinder.xcodeproj -scheme Catinder -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath /tmp/catinder-derived -parallel-testing-enabled NO test
```

Latest full run on 2026-12-04 (iPhone 17, iOS 26.5):

- Unit tests: 17/17 passed.
- UI tests: 18/19 passed.
- Total: 35/36 passed.

One UI test failed because the simulator cancelled a touch interaction. The same category of issue was reproduced and investigated separately, including comparisons between simulator versions.

### 4. CI verification

**CI URL/status:** passed. https://github.com/vloziak/apd-hw-4/actions/runs/47403565791 (commit `0b5a6c5ada1376008e672f0f1b7ad0417ae1b49a`).

- Unit tests: 17/17 passed.
- UI tests: 19/19 passed.
- Total: 36/36 passed, `** TEST SUCCEEDED **`.

The only annotation warning is GitHub's notice that `actions/checkout@v4` targets the deprecated Node.js 20. It is part of the provided workflow, not the app.

### 5. Known limitations and remaining risks

- **Local test environment:** the Mac has 8 GB of memory and showed approximately 60 MB of free memory during the last investigation. UI automation occasionally loses touch events, potentially due to simulator instability or resource pressure. The clean CI run passed all 19 UI tests, which supports this explanation.
- **Filter behavior during loading:** when the user changes the filter while a request is pending, the outdated response is ignored and a new request is made using the selected filter.
- **Final verification:** the complete test suite passed in CI (36/36).
