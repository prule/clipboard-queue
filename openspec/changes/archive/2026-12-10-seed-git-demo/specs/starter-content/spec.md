# starter-content

## MODIFIED Requirements

### Requirement: A first launch creates exactly one starter list

When no save file exists, the app SHALL create a single list named `Git demo` containing 8 items, select it, and place its first item on the clipboard. The app SHALL persist that list immediately, so a first launch and a second launch present the same state.

#### Scenario: First launch with no save file

- **WHEN** the app starts and `~/.clipboardqueue/lists.json` does not exist
- **THEN** the sidebar shows exactly one list, `Git demo`, with 8 items
- **AND** the cursor is on item 01 and that item's text is on the system clipboard

#### Scenario: Relaunch after first launch

- **WHEN** the app is quit and reopened after a first launch
- **THEN** the same single list is present with the cursor where the user left it
- **AND** no additional seed lists are created

### Requirement: Seeded content never resembles personal or financial data

No item created by the app's seed SHALL resemble an email address, phone number, postal address, personal name, account or signup identifier, or payment card number. Seeded items SHALL be shell commands for a self-contained Git demo that only touches a new `demo` folder.

#### Scenario: Inspecting the starter list

- **WHEN** a user, screenshot or bug report shows the seeded list
- **THEN** every item is a short Git or shell command
- **AND** no item contains an `@`, a digit, or a person's name

#### Scenario: First paste is harmless

- **WHEN** a brand-new user pastes immediately after first launch, before reading anything
- **THEN** the pasted text is a command with no trailing newline, so nothing runs until the user presses Return
