# about-panel Specification

## Purpose

Lets anyone tell exactly which build of the app they are running, and find its source.

## Requirements

### Requirement: About identifies the running build

The About Clipboard Queue item in the app menu SHALL open the standard macOS About panel. The panel SHALL show the app's version, the git commit it was built from, and a link to the app's public GitHub repo.

#### Scenario: Built from a commit

- **WHEN** the app was built from a clean checkout and the user opens About
- **THEN** the panel shows the version with that commit in brackets

#### Scenario: Built with uncommitted changes

- **WHEN** the app was built while tracked files had uncommitted changes
- **THEN** the commit is followed by `-dirty`

#### Scenario: Built outside a git checkout

- **WHEN** the app was built from a copy of the source that has no git history
- **THEN** the build succeeds and the panel shows `unknown` in place of the commit

#### Scenario: Following the link

- **WHEN** the user clicks the link in the panel
- **THEN** the GitHub repo opens in the default browser
