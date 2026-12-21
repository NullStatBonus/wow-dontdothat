## Context

The shared settings window draws both the compact menu and a page heading. The report editor measures only the text.

## Goals / Non-Goals

Use shared layout fixes. Keep all host options, commands and dependencies unchanged.

## Decisions

Install the verified minor 17 bundle unchanged. Test the actual settings and report routes. Avoid host resizing hooks and control edits.

## Risks / Trade-offs

LibStub uses the first loaded copy of an equal minor. Update all bundled copies together. Verify this addon alone before testing a mixed install.
