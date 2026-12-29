# Spec Delta

## MODIFIED Requirements

### Requirement: The status bar reports live queue state

The main-window status bar SHALL describe the current relationship between the queue and the clipboard, and SHALL keep the shortcut legend on the right. While the lists are not being saved, the left of the status bar SHALL say that instead, whatever state the queue is in.

#### Scenario: Running

- **WHEN** the queue is running and the lists are saved
- **THEN** the left of the status bar reads `Queue holds the clipboard`

#### Scenario: Parked

- **WHEN** the queue has parked because the user copied something else and the lists are saved
- **THEN** the left of the status bar reads `Parked — you copied something else`

#### Scenario: Lists not saved

- **WHEN** the lists are not being saved, and the queue is running, parked or at the end of a list, or the active list is empty
- **THEN** the left of the status bar reads `Not saved — changes will be lost when you quit`
- **AND** the primary control still reads `Next item` or `Resume` as usual

#### Scenario: Shortcut legend

- **WHEN** the main window is open in any state
- **THEN** the right of the status bar reads `⌃⌥→ skip · ⌃⌥← back`

## ADDED Requirements

### Requirement: The popover says when lists aren't saved

The caption of the popover's clipboard card (design 1b) SHALL read `Clipboard`, and SHALL read `Clipboard · not saved` while the lists are not being saved.

#### Scenario: Lists saved

- **WHEN** the popover is open and the lists are saved
- **THEN** the caption reads `Clipboard`

#### Scenario: Lists not saved

- **WHEN** the popover is open and the lists are not being saved
- **THEN** the caption reads `Clipboard · not saved`
