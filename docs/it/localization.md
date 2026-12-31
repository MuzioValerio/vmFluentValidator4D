# Messaggi e lingue

🇬🇧 [This page in English](../en/localization.md)

## Cambiare un messaggio

`WithMessage` vale per il validatore scritto **subito prima**:

```pascal
RuleFor<string>('Notes')
  .MaxLength(500)
  .WithMessage('{PropertyName} is too long: at most {MaxLength} characters');
```

`{PropertyName}` è sempre disponibile. Gli altri segnaposto dipendono dal validatore:

| Validatori | Segnaposto |
|---|---|
| `Length` | `{MinLength}`, `{MaxLength}` |
| `MinLength`, `MaxLength` | quello con lo stesso nome |
| `Equal`, `NotEqual`, `GreaterThan`, `LessThan` e le versioni `OrEqual` | `{ComparisonValue}` |
| `InclusiveBetween`, `ExclusiveBetween` | `{From}`, `{To}` |
| `PrecisionScale` | `{ExpectedPrecision}`, `{ExpectedScale}` |

> Un messaggio senza `{` passa da `Format`, con il nome della proprietà al posto di `%s`. In quel
> caso scrivi il segno di percentuale come `%%`, altrimenti viene sollevata un'eccezione.

## Cambiare lingua

La lingua predefinita è l'inglese e l'italiano è incluso. L'impostazione vale per tutta
l'applicazione (unit `FluentValidator.Messages`):

```pascal
TValidationLanguages.Culture := 'it';
Res := Validator.Validate(Customer);

TValidationLanguages.Culture := 'en';
```

Funziona anche un codice regionale come `'it-IT'`. Se manca una traduzione viene usato il messaggio
inglese. I messaggi impostati con `WithMessage` non vengono tradotti.

## Aggiungere una lingua

Deriva una classe da `TValidationLanguage` e aggiungi i testi; quelli che ometti restano in inglese:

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

Registrala all'avvio dell'applicazione:

```pascal
TValidationLanguages.RegisterLanguage(TFrenchLanguage.Create('fr'));
TValidationLanguages.Culture := 'fr';
```

Le chiavi sono le costanti di `TMsgKey`; l'elenco completo è nel
[README principale](../../README.it.md#chiavi-dei-messaggi).

---

← [RuleSet](rulesets.md) | [Indice](README.md) | [Nomi e codici d'errore](names-and-codes.md) →
