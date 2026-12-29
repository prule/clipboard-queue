# Spec Delta

## ADDED Requirements

### Requirement: A lists file that can't be read is kept

When `~/.clipboardqueue/lists.json` exists but can't be read at launch, the app SHALL keep its contents unchanged. It SHALL rename the file to `lists.unreadable.json` in the same folder, or to the first free name of `lists.unreadable-2.json`, `lists.unreadable-3.json` and so on, and SHALL NOT overwrite any existing file. It SHALL then start as on a first launch, and SHALL show an alert that says the lists could not be read, the reason, and the path of the kept file.

#### Scenario: File is damaged

- **WHEN** the app launches and `lists.json` is not a valid lists file, for example after a typo in a hand edit
- **THEN** `lists.unreadable.json` holds exactly the bytes that `lists.json` held
- **AND** the app starts with the starter list, saved to a new `lists.json`
- **AND** an alert names the reason and the path of the kept file

#### Scenario: An earlier kept file exists

- **WHEN** `lists.json` can't be read and `lists.unreadable.json` already exists
- **THEN** the file is kept as `lists.unreadable-2.json`
- **AND** `lists.unreadable.json` is unchanged

#### Scenario: File can't be renamed

- **WHEN** `lists.json` can't be read and can't be renamed, for example because the folder is read-only
- **THEN** `lists.json` is left exactly as it was, and the app writes nothing to it until it is relaunched
- **AND** the app starts with the starter list in memory and stays usable
- **AND** the alert says that the file was left in place and that changes won't be saved

#### Scenario: Restoring the kept file

- **WHEN** the user quits the app, repairs the kept file, renames it to `lists.json` and relaunches
- **THEN** their lists, items and cursor positions are loaded from it and no alert is shown

#### Scenario: Valid file with no lists

- **WHEN** the app launches and `lists.json` is a valid lists file that holds no lists
- **THEN** it is loaded as it is: nothing is renamed, no starter list is added and no alert is shown

### Requirement: The user is told when lists aren't being saved

When the latest attempt to save the lists has failed, or the app is not saving because an unreadable file could not be renamed, the app SHALL say so in the main window and in the popover until a save succeeds. A failed save SHALL NOT show an alert, move the cursor, park the queue or change the clipboard.

#### Scenario: A save fails

- **WHEN** the user changes a list or advances the queue and the lists file can't be written
- **THEN** the main window and the popover say that the lists are not saved
- **AND** the change is kept in memory and the queue carries on as usual

#### Scenario: Saving works again

- **WHEN** a save has failed, the cause goes away, and the user makes another change
- **THEN** all the lists, including the earlier unsaved changes, are written to `lists.json`
- **AND** the window and the popover stop saying that the lists are not saved
