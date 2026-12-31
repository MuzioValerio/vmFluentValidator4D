# Changelog

## 1.1.1 (2026-12-31)

### Added

- Linux64 is now a verified platform: the whole test suite passes. `Tests/build.ps1` has a new
  `-LinuxSdk` parameter for the folder of the Linux SDK.
- Step-by-step documentation in `docs`, in English and Italian.

### Fixed

- `When` and `Unless` had no effect on `SetValidator`: the child validator ran even when the
  condition was false. It is now skipped, in `RuleFor` and in `RuleForEach`.
- With two or more `When` / `Unless` in the same chain, every conditional validator used the last
  condition, so an invalid value could be accepted. Each validator now uses the condition that
  precedes it.

### Compatibility

A rule that has `SetValidator` after `When` or `Unless` can now report fewer errors, because the child
is no longer validated when the condition excludes it. To always validate the child, put
`SetValidator` before the condition or in a separate `RuleFor`.

A chain with more than one `When` or `Unless` can report different errors, more or fewer, because the
validators written before the last condition now follow their own. Chains with a single condition are
not affected.

## 1.1 (2026-12-31)

### Added

- **RuleSets**: `RuleSet(Name, Proc)` groups rules that only run when requested with
  `Validate(Entity, ['Name'])`. Child validators inherit the request. `TRuleSets.Default` selects
  the rules outside every RuleSet, `TRuleSets.All` selects everything.
- `IRuleSetValidator<T>`, which extends `IValidator<T>` with the RuleSet overload of `Validate`.
- `WithName` sets the name shown in messages; `OverridePropertyName` changes the `PropertyName`
  reported by the error.
- `WithErrorCode` sets a stable, language-independent error code, read with
  `TValidationError.CodeOf(Error)` or `IValidationErrorWithCode`. The default is the message key.
- `ValidateAndThrow` raises `EValidationException` when there are errors;
  `EValidationException.RaiseIfInvalid(Result)` does the same for any `IValidator<T>`.
- `IncludeRules` runs the rules of another validator for the same entity (`Include` in .NET).

### Fixed

- The runtime package project did not declare the BPL suffix, so the IDE looked for
  `vmFluentValidator.bpl` instead of, for example, `vmFluentValidator370.bpl`.

### Compatibility

Code that uses the 1.0 library compiles and behaves the same without changes. The one exception
is code that implements `IRuleBuilderOptions<T, TProp>` by hand: the interface has three new
methods (`WithName`, `OverridePropertyName`, `WithErrorCode`).

## 1.0 (2026-10-19)

First public release.
