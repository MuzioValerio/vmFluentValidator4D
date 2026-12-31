# Messages and languages

🇮🇹 [Questa pagina in italiano](../it/localization.md)

## Change a message

`WithMessage` applies to the validator that comes **just before** it:

```pascal
RuleFor<string>('Notes')
  .MaxLength(500)
  .WithMessage('{PropertyName} is too long: at most {MaxLength} characters');
```

`{PropertyName}` is always available. The others depend on the validator:

| Validators | Placeholders |
|---|---|
| `Length` | `{MinLength}`, `{MaxLength}` |
| `MinLength`, `MaxLength` | the one with the same name |
| `Equal`, `NotEqual`, `GreaterThan`, `LessThan` and the `OrEqual` versions | `{ComparisonValue}` |
| `InclusiveBetween`, `ExclusiveBetween` | `{From}`, `{To}` |
| `PrecisionScale` | `{ExpectedPrecision}`, `{ExpectedScale}` |

> A message without `{` goes through `Format`, with the property name as `%s`. In that case write a
> literal percent sign as `%%`, otherwise an exception is raised.

## Change language

English is the default and Italian is included. The setting is global to the application (unit
`FluentValidator.Messages`):

```pascal
TValidationLanguages.Culture := 'it';
Res := Validator.Validate(Customer);

TValidationLanguages.Culture := 'en';
```

A regional code such as `'it-IT'` works too. If a translation is missing, the English message is
used. Messages set with `WithMessage` are not translated.

## Add a language

Derive a class from `TValidationLanguage` and add the templates; the ones you leave out stay in
English:

```pascal
type
  TFrenchLanguage = class(TValidationLanguage)
  protected
    procedure FillTemplates; override;
  end;

implementation

procedure TFrenchLanguage.FillTemplates;
begin
  Add(TMsgKey.NotEmpty,  '{PropertyName} ne peut pas être vide');
  Add(TMsgKey.MaxLength, '{PropertyName} ne peut pas dépasser {MaxLength} caractères');
end;
```

Register it when the application starts:

```pascal
TValidationLanguages.RegisterLanguage(TFrenchLanguage.Create('fr'));
TValidationLanguages.Culture := 'fr';
```

The keys are the constants of `TMsgKey`; the full list is in the
[main README](../../README.md#message-keys).

---

← [RuleSets](rulesets.md) | [Contents](README.md) | [Names and error codes](names-and-codes.md) →
