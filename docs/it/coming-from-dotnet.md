# Per chi viene da FluentValidation .NET

🇬🇧 [This page in English](../en/coming-from-dotnet.md)

La libreria segue quella .NET nei nomi e nelle idee. Questa pagina elenca che cosa scrivere e che
cosa si comporta in modo diverso.

## Equivalenze

| .NET | Delphi |
|---|---|
| `AbstractValidator<T>` | `TValidator<T>` |
| `InlineValidator<T>` | un'istanza di `TValidator<T>` |
| `RuleFor(x => x.Name)` | `RuleFor<string>('Name')` |
| `RuleForEach(x => x.Orders)` | `RuleForEach<TOrder>('Orders', function ...)` |
| `RuleFor(x => x)` | `RuleForObject('Name')` |
| `EmailAddress()` | `EmailAddress` |
| `IsInEnum()` | `IsInEnum(TypeInfo(TMyEnum))` |
| `NotEmpty()` su una collezione | `NotEmptyCollection` |
| `SetValidator(new ...)` | `SetValidator(TMyValidator.Create)` |
| `Include(new ...)` | `IncludeRules(TMyValidator.Create)` |
| `RuleSet("A", () => ...)` | `RuleSet('A', procedure ...)` |
| `Validate(x, o => o.IncludeRuleSets("A"))` | `Validate(X, ['A'])` |
| `ValidateAndThrow`, `ValidationException` | `ValidateAndThrow`, `EValidationException` |
| `WithName`, `OverridePropertyName`, `WithErrorCode`, `WithMessage` | stessi nomi |
| `WithSeverity(Severity.Warning)` | `WithSeverity(svWarning)` |
| `Cascade(CascadeMode.Stop)` | `Cascade(cmStop)` |
| `ClassLevelCascadeMode = CascadeMode.Stop` | `Cascade(cmStop)` chiamato sul validatore |

## Differenze

- **`When` e `Unless` vanno prima dei validatori**, non dopo, e non controllano `SetValidator`. Vedi
  [Condizioni](conditions.md).
- **Le stringhe non sono mai `null`.** Un campo facoltativo è una stringa vuota, che alcuni
  validatori rifiutano. Vedi [Stringhe vuote](built-in-validators.md#stringhe-vuote).
- **I valori di confronto sono interi o stringhe.** Per decimali, date o un'altra proprietà usa
  `Must` o `RuleForObject`.
- **I codici d'errore predefiniti** non hanno il suffisso `Validator`: `NotEmpty` invece di
  `NotEmptyValidator`.
- **Il nome della proprietà è una stringa**, controllata alla creazione del validatore e non dal
  compilatore.
- **Le gravità sono due**, `svError` e `svWarning`.

## Non disponibili

- Validazione asincrona (`MustAsync`, `ValidateAsync`)
- `DependentRules`, prevista per la versione 1.2
- `WithState` e lo stato personalizzato
- Blocchi `When` che contengono più `RuleFor`
- Strumenti per i test come `TestValidate`

---

← [Gravità, cascata ed eccezioni](severity-and-cascade.md) | [Indice](README.md)
