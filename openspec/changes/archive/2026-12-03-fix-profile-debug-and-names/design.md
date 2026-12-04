## Decisions

1. **Wrap `ResetProfile` and `CopyProfile` on the database object.** AceDB fires no callback before either, so the flags must be read before the call. The bundled library is not changed.
2. **Test settings keep carrying their own flags.** While they switch the profile, the callbacks change nothing and write no line.
3. **One function escapes a profile name** (`TestSettings.Shown`), used wherever a name is shown.
4. **The standard profile control is adjusted through its handler.** AceDBOptions keeps one handler for each database, so the bundled library and other addons are not affected.

## Risks

- `ResetDB` copies AceDB's methods onto the object again and removes the wrappers until the next load. The addon never calls it.
