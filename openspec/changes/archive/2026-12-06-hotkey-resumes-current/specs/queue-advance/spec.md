## MODIFIED Requirements

### Requirement: The user advances the queue explicitly

The app SHALL advance the queue only in response to an explicit user action: the primary button, the `Skip` / `Back` controls, the popover `→` / `←` controls, a row click, the `Queue` menu items, or the global hot keys `⌃⌥→` and `⌃⌥←`. The app SHALL NOT observe, intercept, or infer paste events. The `⌃⌥→` hot key and the `Queue › Next item` menu item SHALL behave exactly like the primary button.

#### Scenario: Paste alone does not advance

- **WHEN** the user pastes the current item into another application and takes no further action
- **THEN** the cursor stays where it is
- **AND** the same item remains on the clipboard, so pasting again inserts the same text

#### Scenario: Hot key advances without any permission prompt

- **WHEN** the queue is running and the user presses `⌃⌥→` while any application is frontmost
- **THEN** the queue advances one item and the new item is on the clipboard
- **AND** the app has requested no Accessibility or Input Monitoring permission

#### Scenario: Advancing from a parked queue resumes it

- **WHEN** the queue is parked and the user presses the primary button (`Resume`), presses `⌃⌥→`, or chooses `Queue › Next item`
- **THEN** the queue resumes with the cursor unchanged
- **AND** the current item is back on the clipboard, so the item the user had not yet pasted is not skipped

#### Scenario: Skipping from a parked queue moves on

- **WHEN** the queue is parked and the user presses `Skip` in the main window or `→` in the popover
- **THEN** the cursor moves to the next item, honouring the end-of-list setting
- **AND** the queue resumes with that item on the clipboard, unless the end-of-list setting is `Stop` and the cursor was already on the last item, in which case it stays parked

#### Scenario: Resuming at the end of a list

- **WHEN** the end-of-list setting is `Stop`, the queue has parked on the last item, and the user presses `⌃⌥→`
- **THEN** the queue resumes on the last item and puts it on the clipboard
- **AND** pressing `⌃⌥→` again parks the queue at the end of the list
