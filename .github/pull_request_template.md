## Summary

<!-- Briefly describe what changed and why. -->

## Target & Verification Checklist

- [ ] Target branch matches the 3-tier workflow (`feat/*`/`fix/*`/`docs/*`/`chore/*` -> `development`, or release `development` -> `main`)
- [ ] `powershell -ExecutionPolicy Bypass -File .\scripts\verify.ps1` passed locally with exit code `0`
- [ ] `CHANGELOG.md` and `README.md` updated where relevant
- [ ] Zero hardcoded user paths, credentials, tokens, or third-party upstream skill copies
