## MODIFIED Requirements

### Requirement: No surface promises paste interception

No text in the app SHALL state or imply that the app watches for, intercepts, or reacts to system-wide paste events.

#### Scenario: Status bar copy

- **WHEN** the main window (design 1a) is open
- **THEN** the status bar does not contain the phrase `Watching for ⌘V system-wide` or any equivalent claim

#### Scenario: Control labels

- **WHEN** any control that advances the queue is visible, in the window or the popover
- **THEN** its label describes moving to the next item, not simulating or intercepting a paste

#### Scenario: Item list row tags

- **WHEN** the main window (design 1a) shows a list with the cursor on item 4 of 20
- **THEN** items 1–3 are tagged `DONE`, item 4 is tagged `ON CLIPBOARD`, items 5–20 carry no tag, and no row is tagged `PASTED` or any other word claiming a paste was detected

#### Scenario: Row tags when parked

- **WHEN** the queue is parked
- **THEN** the row tags follow the cursor exactly as while running, and still no row is tagged `PASTED`

#### Scenario: Row tags at the ends of a list

- **WHEN** the cursor is on the first item
- **THEN** no row is tagged `DONE`
- **WHEN** the queue reaches the end of the list and stops on the last item
- **THEN** every row but the last is tagged `DONE` and the last is tagged `ON CLIPBOARD`
- **WHEN** the active list is empty
- **THEN** the item list shows no rows and no tags
