# Changelog

## 1.1 (unreleased)

### Added

- **RuleSets**: `RuleSet(Name, Proc)` groups rules that only run when requested with
  `Validate(Entity, ['Name'])`. Child validators inherit the request. `TRuleSets.Default` selects
  the rules outside every RuleSet, `TRuleSets.All` selects everything.
- `IRuleSetValidator<T>`, which extends `IValidator<T>` with the RuleSet overload of `Validate`.

Code written for 1.0 compiles and behaves the same without changes.

## 1.0 (2026-10-19)

First public release.
