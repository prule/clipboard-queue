# Spec Delta

## MODIFIED Requirements

### Requirement: Existing user data is never replaced by seeding

The app SHALL seed only when no save file exists, or when the existing one can't be read. An existing `lists.json` that can be read SHALL be loaded as-is and never overwritten, merged with, or migrated to the current seed. One that can't be read SHALL be kept, as `list-storage-location` describes, and never overwritten by the seed.

#### Scenario: Upgrading over an older install

- **WHEN** a user who has previously run the app installs a build with different seed content
- **THEN** their existing lists, items and cursor positions are preserved exactly
- **AND** no starter list is added

#### Scenario: Deliberate reset

- **WHEN** the user deletes `lists.json` and relaunches
- **THEN** the app seeds fresh, as on a first launch

#### Scenario: Existing file can't be read

- **WHEN** the app launches and `lists.json` exists but can't be read
- **THEN** the app shows the starter list
- **AND** the contents of the unreadable file are still on disk, unchanged
