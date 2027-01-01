## MODIFIED Requirements

### Requirement: Initial public settings
The initial public keys SHALL match the Public registry scenario. Existing saved values SHALL override defaults. Public setters SHALL reuse current model limits and canonical enum mappings; channel input MAY be case-insensitive but SHALL resolve to existing canonical channel names.

#### Scenario: Public registry
- **WHEN** a supported key is read or written
- **THEN** the following types, defaults and scopes apply:

| Key | Type / values | New-install default | Scope |
| --- | --- | --- | --- |
| enabled | on/off | on | profile |
| nudge | mark/ask/everything; get may return custom | ask | derived profile |
| watch.spells | on/off | on | profile |
| watch.professions | on/off | on | profile |
| watch.shopping | on/off | on | profile |
| alerts | on/off | on | profile |
| appearance.message | on/off | on | profile |
| appearance.chat | on/off | on | profile |
| appearance.toast.background-opacity | integer 0–100 | 100 | shared notices |
| appearance.toast.text-opacity | integer 0–100 | 100 | shared notices |
| appearance.toast.scale | integer 25–250 | 100 | shared notices |
| appearance.explanation.background-opacity | integer 0–100 | 100 | profile |
| appearance.explanation.text-opacity | integer 0–100 | 100 | profile |
| appearance.explanation.scale | integer 25–250 | 100 | profile |
| alert.cooldown | integer 1–30 seconds | 3 | profile |
| alert.channel | Master/SFX/Music/Ambience/Dialog | Master | profile |

### Requirement: Log primary command and aliases
`/ddt log` SHALL be the primary documented diagnostic report command. `/ddt export` SHALL remain an exact compatibility alias invoking the same report builder and window, without changing settings, savings or gameplay data and without clearing. Rank observations the report builder already records SHALL remain permitted. `/ddt log clear` SHALL confirm diagnostic-only clearing. `/ddt clear` SHALL remain a spelling of `/ddt log clear` and SHALL ask the same question.

#### Scenario: Equivalent report
- **WHEN** log and export run against the same state
- **THEN** both open the same report window, with the short summary, without changing settings, savings or gameplay data

#### Scenario: Cancel clear
- **WHEN** log clear is requested then cancelled
- **THEN** no diagnostics, settings or savings are cleared and chat says nothing

#### Scenario: Legacy clear
- **WHEN** clear runs
- **THEN** it asks first, and only a confirmed question empties the log entries, without touching ledger, purchase record, probe snapshots or settings

#### Scenario: Docs
- **WHEN** About, help, README or a debugging instruction is shown
- **THEN** log is the main report command, and only topic help and the command guide name export as a compatibility alias
