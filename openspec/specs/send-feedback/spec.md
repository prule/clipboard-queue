# send-feedback Specification

## Purpose

Lets the user report a problem or an idea from inside the app, without losing what they typed and without anything being sent unasked.

## Requirements

### Requirement: Feedback can be written in the app

The app menu SHALL have a `Send Feedback…` item directly below About. It SHALL open a window that asks for a message and an optional email, and that says where they are sent.

#### Scenario: Opening the window

- **WHEN** the user chooses `Send Feedback…`
- **THEN** the feedback window opens in front, and choosing the item again brings the same window forward

#### Scenario: No message

- **WHEN** the message is empty or only blank space
- **THEN** `Send` is disabled

#### Scenario: Closing with a draft

- **WHEN** the user closes the window before sending and opens it again without quitting the app
- **THEN** the message and the email are still there

### Requirement: Feedback is sent only when the user presses Send

Pressing `Send` SHALL submit the message and the email exactly as typed, with the app's name, version and build. Nothing else SHALL be sent, and nothing SHALL be sent at any other time.

#### Scenario: Sent

- **WHEN** the user presses `Send` and the form accepts it
- **THEN** the window says that the feedback was sent, and the message and the email are cleared

#### Scenario: Special characters

- **WHEN** the message contains line breaks, emoji, or characters such as `+`, `&` and `=`
- **THEN** it arrives exactly as typed

#### Scenario: While sending

- **WHEN** the feedback is being sent
- **THEN** the message, the email and `Send` are disabled, so it can't be changed or sent twice

### Requirement: A failed send keeps the text

When feedback can't be sent, the window SHALL say so with the reason, SHALL keep the message and the email, and SHALL allow another try.

#### Scenario: Offline

- **WHEN** the user presses `Send` and there is no connection
- **THEN** the window says that the feedback couldn't be sent and why, and the text is still there

#### Scenario: Refused

- **WHEN** the form answers with an error
- **THEN** the window says that the feedback couldn't be sent and gives the status code, and the text is still there
