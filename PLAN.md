# HW4 Student Plan

## Approach

In this homework I build Catinder app with UIKit. It has two screens:
discovery, where I see one cat and can go to the next one or save it, and
favorites, where I see all saved cats and can remove them. I don't change
`Cat`, `CatService`, `FixtureCatService` or the fixture values and delay in
`Fixtures.swift`, and I don't change starter tests. I keep the
`CatinderUITests` target and folder, and I don't use name
`HW4GradingTests`, because the grader puts its own tests there.

I use MVC, like in HW3. **Model** is `Cat`, `FixtureCatService`, my
`AppConfig`, `FavoritesStore` and `BreedFilterStore`. **View** is my reusable
`FavoriteCell` and the labels and buttons on discovery screen. Views only
show data. **Controllers** are `DiscoveryViewController` and
`FavoritesViewController`. I build all views in code with `UIStackView` and
`NSLayoutConstraint`, without storyboards.

### Launch settings

`AppConfig` reads the environment variables that grader passes on launch.
For `CATINDER_SCENARIO` it creates **new** `FixtureCatService` every launch,
with `failFirst: true` only for `fail-first`. A launch without a scenario uses
same fixture service, so app works offline and never calls the
network. If `CATINDER_RESET=1`, I clear favorites and set the breed filter
back to `all` in `SceneDelegate` before the first screen is shown. Without
this flag I never clear them.

### One shared store and one service

I create one `FavoritesStore`, one `BreedFilterStore` and one service in
`SceneDelegate` and pass them into the screens through `init`. So both screens
look at the same favorites, and retry, next and the filters use the same
service instance, like the task asks. Controllers don't keep their own copy of
favorites, they read `store.cats` every time they reload. After every change
the store posts a notification, so the favorites list and the "Saved" title
of the favorite button update even when the change happened on the other
screen.

### Favorites and persistence

`FavoritesStore` keeps an array of `Cat` in insertion order. `add` appends the
cat only if its id is not saved yet, so saving twice changes nothing. `remove`
deletes the cat by id, and if I save it again it goes to the end. After every
change the store writes the whole array as JSON into
`Application Support/favorites.json` with `.atomic`. I save the whole `Cat`,
not only the id, so the favorites screen can show the image and breed after
relaunch.

I chose a file and not `UserDefaults`, because a UI test can kill the app one
second after a tap. A file is written to disk right away, and `UserDefaults`
can save later, so the last change could be lost.

### Discovery screen

The screen has three states: loading, cat and error. I keep the state in one
enum, so only one state can be on screen at a time.

- **Loading:** `cat.loading` spinner is shown, `cat.image` and `cat.name`
  are hidden, `cat.next`, `cat.favorite` and `cat.retry` are disabled and
  hidden. Only disabling is not enough: my UI test showed that XCUITest still
  says a disabled button is hittable, and the grader checks that next and
  favorite are not hittable while loading.
- **Cat:** `cat.image` shows `UIImage(systemName: cat.imageName)`,
  `cat.name` shows the name and has `accessibilityValue` equal to the cat id
  (for example `milo`).
- **Error:** `cat.error` text and `cat.retry` button are shown. Next and
  favorite are hidden, because there is no cat to save.

The request runs in a `Task`, so the UI stays responsive while it waits. I
keep the running task in `currentRequest` and don't start a new request if it
is not `nil`, so only one request is in flight. Next and retry ask the same
service for the next cat. Favorite saves the cat that is on screen now, and
a second tap does nothing, because the store ignores a saved id.

### Navigation

I use `UITabBarController` with two tabs: discovery is first and selected on
launch, favorites is second. I set `nav.discovery` and `nav.favorites` on the
`tabBarItem`, and UIKit gives these identifiers to the tab buttons. Tabs keep
their screens in memory and don't recreate them, so going back to discovery
doesn't start a new request, and the tab bar works even while a cat is
loading.

### Favorites screen

`FavoritesViewController` has a `UITableView` with saved cats in store
order, so the earliest is at the top. Each row is a `FavoriteCell` with the
cat image, name and breed. The cell itself has identifier `favorite.<id>` and
`accessibilityValue` equal to the id, so there is exactly one element with
this identifier. The trash button inside has `favorite.remove.<id>`. The
remove closure uses the cat id and not the row number, because the row number
can be old by the time of the tap. When the list is empty I hide the table
and show a label `favorites.empty`. The table reloads in `viewWillAppear` and
when the store posts a change.

## Bonus task

I did bonus,discovery has three buttons at the top: `breed.all`,
`breed.tabby` and `breed.siamese`. The selected one is filled and has the
`selected` accessibility trait. Below them is a label `breed.selection`
("Showing: Tabby") with `accessibilityValue` `all`, `tabby` or `siamese`.

`BreedFilter` is an enum with these three cases. `breedID` gives `nil` for
`all` and the raw value for the others, and every request (first cat, next,
retry, filter tap) uses the active filter. `BreedFilterStore` saves the
filter to `breed-filter.txt` right away, like favorites, and reads it on
launch. If the file is missing or broken, it uses `all`. Reset makes it `all`
again. A new service starts every filter at its first result, so after a
relaunch with Siamese the first cat is Luna.

One case is not described in the task: a filter tap while a request is still
running. I can't start a second request, so the selection changes at once,
and when the running request finishes, the app sees that the filter is
different, ignores this result and asks again with the new filter. So the cat
on screen always matches the selected filter. Filters never change favorites.

## Milestones

- [x] Launch settings (`AppConfig`) and `FavoritesStore` with persistence
- [x] Discovery screen with loading, cat and error states
- [x] Tab navigation and favorites screen
- [x] Unit and UI tests
- [x] Optional breed filter bonus, if attempted
- [x] Local verification (CI review after push)
- [x] Final diff and evidence review

## Risks and checks

- **Favorites are lost after the test kills the app:** I write to a file
  right after every change, and I test it with a new store that reads the same
  file.
- **Reset on every launch:** if I clear favorites without checking the flag,
  persistence breaks. I clear only when `CATINDER_RESET == "1"`.
- **Two requests at the same time:** a fast double tap on next could skip a
  cat. I disable the buttons and check the state before starting a request.
- **Wrong identifier:** one typo in an identifier means 0 points for the
  whole category. I copy them from TASKS_AND_GRADES.md and check them in my UI
  tests.
- **Identifier on the wrong element:** I set identifiers on the real elements
  that tests tap, not on wrappers around them.
- **Old cat visible while loading:** in loading state `cat.image` and
  `cat.name` must be hidden, not only disabled.
- **Disabled is still hittable:** a disabled `UIButton` is still hittable for
  XCUITest, so next and favorite are hidden when there is no cat.
- **Two elements with the same identifier:** if both the cell and its label
  had `favorite.milo`, a query for it would find two elements and reading its
  value would fail. Only the cell has it, and my UI tests read the value with
  a query for any element type.
- **Filter tap during loading:** the old result is ignored and the app asks
  again, so a Tabby filter never shows Luna.
- **Crash when a store is destroyed on iOS 26.1:** all my code is on the
  main actor by default, and with iOS 18 as the minimum version Swift uses a
  back-deploy function `swift_task_deinitOnExecutorMainActorBackDeploy` when
  such an object is destroyed. On the iOS 26.1 simulator with Xcode 26.6 this
  function crashed with `malloc: pointer being freed was not allocated`, so
  unit tests that create and destroy stores crashed (the same error as in my
  HW3). `FavoritesStore` and `BreedFilterStore` don't need the main actor, so
  I marked them `nonisolated final class`. After that all unit tests pass on
  iOS 26.1 and 26.5.
- **Lost taps on an overloaded simulator:** in each full run one UI test
  failed, and every time it was a different test (Retry, a filter button, a
  remove button). I added temporary logging of every touch in the window: the
  touch reached the right button, but iOS cancelled it
  (`phase = cancelled`) with `_UISystemGestureGateGestureRecognizer`, a
  system gesture recognizer, so `UIButton` correctly didn't fire. The same
  tests pass when I run them again, and on iOS 26.1 the retry test passed 5
  of 5 times with a normal `ended` touch. My Mac has 8 GB memory, and during
  the runs only about 60 MB were free and the load average was 13–18, so the
  simulator is overloaded. I can't fix this in the app, and the logging is
  removed again. The CI run on a clean machine is the better check.

## Verification plan

**Unit tests** (`CatinderTests`):
- favorites start empty, keep insertion order and don't add the same cat twice;
- remove and add again puts the cat at the end;
- a new store with the same file sees the same favorites (relaunch);
- `removeAll` clears the file;
- `AppConfig` reads scenario and reset, and the `fail-first` service fails
  once and then returns `milo`;
- discovery screen: retry after a failure shows `milo`, tapping favorite
  twice saves the cat once, and a filter tap during loading shows a cat of
  the new filter;
- breed filter: default `all`, saved between launches, reset gives `all`, a
  broken file gives `all`, and filters map to `nil`, `"tabby"`, `"siamese"`.

**UI tests** (`CatinderUITests`):
- `loading` scenario shows `cat.loading`, and next and favorite are not
  hittable;
- `success` shows `milo`, then next shows `luna`, `leo`, `milo`;
- `fail-first` shows `cat.error`, and retry shows `milo`;
- navigation: both tabs exist and are hittable, discovery is selected first,
  and tabs work while a request is pending;
- favorites: empty state, add, add again, order, remove, remove and save again
  goes to the end, removing the last cat shows the empty state, going back to
  discovery shows the same cat without loading;
- relaunch without reset keeps added cats and removed cats stay removed, and
  reset clears them;
- bonus: selection values, Tabby gives `milo`, `leo`, `milo`, Siamese gives
  `luna`, the filter survives relaunch and reset gives `all`, switching
  filters keeps favorites and a filtered cat can be saved and removed.

My tests don't use random values or network. In UI tests I wait with
`waitForExistence(timeout:)` and `XCTNSPredicateExpectation`, which only wait
until an element appears or gets a value. The only fixed wait is in the
discovery unit tests: they wait 1.5 or 2.5 seconds, because the fixture always
waits 1 second per request and I must not change it.

Final command is exactly the one from README:

```
xcodebuild -project Catinder.xcodeproj -scheme Catinder -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath /tmp/catinder-derived -parallel-testing-enabled NO test
```

I also check that GitHub Actions run is green after push.
