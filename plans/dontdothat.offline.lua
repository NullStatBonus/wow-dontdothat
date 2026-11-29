-- Offline hooks for plans/dontdothat.yaml (the offline block only; replay hooks are in dontdothat.hooks.lua).
return {
    -- The fake client reads the TOC version, so the entry answers it: major*10000 + minor*100 + patch of ns.version.
    version_reported = function(ctx)
        local major, minor, patch = tostring(ctx.ns.version):match("^(%d+)%.(%d+)%.(%d+)")
        return ctx.entry("version") == major * 10000 + minor * 100 + patch
    end,
}
