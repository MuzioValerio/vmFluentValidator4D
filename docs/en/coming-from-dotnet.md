# Coming from FluentValidation .NET

🇮🇹 [Questa pagina in italiano](../it/coming-from-dotnet.md)

The library follows the .NET one in names and ideas. This page lists what to write and what behaves
differently.

## Equivalents

| .NET | Delphi |
|---|---|
| `AbstractValidator<T>` | `TValidator<T>` |
| `InlineValidator<T>` | an instance of `TValidator<T>` |
| `RuleFor(x => x.Name)` | `RuleFor<string>('Name')` |
| `RuleForEach(x => x.Orders)` | `RuleForEach<TOrder>('Orders', function ...)` |
| `RuleFor(x => x)` | `RuleForObject('Name')` |
| `EmailAddress()` | `EmailAddress` |
| `IsInEnum()` | `IsInEnum(TypeInfo(TMyEnum))` |
| `NotEmpty()` on a collection | `NotEmptyCollection` |
| `SetValidator(new ...)` | `SetValidator(TMyValidator.Create)` |
| `Include(new ...)` | `IncludeRules(TMyValidator.Create)` |
| `RuleSet("A", () => ...)` | `RuleSet('A', procedure ...)` |
| `Validate(x, o => o.IncludeRuleSets("A"))` | `Validate(X, ['A'])` |
| `ValidateAndThrow`, `ValidationException` | `ValidateAndThrow`, `EValidationException` |
| `WithName`, `OverridePropertyName`, `WithErrorCode`, `WithMessage` | same names |
| `WithSeverity(Severity.Warning)` | `WithSeverity(svWarning)` |
| `Cascade(CascadeMode.Stop)` | `Cascade(cmStop)` |
| `ClassLevelCascadeMode = CascadeMode.Stop` | `Cascade(cmStop)` called on the validator |

## Differences

- **`When` and `Unless` go before the validators**, not after, and do not control `SetValidator`.
  See [Conditions](conditions.md).
- **Strings are never `null`.** An optional field is an empty string, which some validators reject.
  See [Empty strings](built-in-validators.md#empty-strings).
- **Comparison values are integers or strings.** For decimals, dates or another property, use `Must`
  or `RuleForObject`.
- **Default error codes** have no `Validator` suffix: `NotEmpty` instead of `NotEmptyValidator`.
- **The property name is a string**, checked when the validator is created and not by the compiler.
- **There are two severities**, `svError` and `svWarning`.

## Not available

- Asynchronous validation (`MustAsync`, `ValidateAsync`)
- `DependentRules`, planned for version 1.2
- `WithState` and custom state
- `When` blocks that contain several `RuleFor`
- Test helpers such as `TestValidate`

---

← [Severity, cascade and exceptions](severity-and-cascade.md) | [Contents](README.md)
