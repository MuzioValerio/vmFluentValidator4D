# Validatori inclusi

🇬🇧 [This page in English](../en/built-in-validators.md)

Tutti i metodi di questa pagina seguono `RuleFor` e si possono concatenare. I messaggi predefiniti
sono in inglese; per cambiarli vedi [Messaggi e lingue](localization.md).

## Presenza

```pascal
RuleFor<string>('Name').NotEmpty;
RuleFor<TAddress>('Address').NotNull;
RuleFor<TArray<string>>('Tags').NotEmptyCollection;
```

| Metodo | È valido quando |
|---|---|
| `NotNull` / `Null` | il valore è / non è assegnato. Utile soprattutto per gli oggetti |
| `NotEmpty` | la stringa contiene qualcosa oltre agli spazi, il numero non è 0, l'oggetto non è `nil` |
| `Empty` | il contrario di `NotEmpty` |
| `NotEmptyCollection` | l'array, la lista o il dizionario ha almeno un elemento |

> **Liste:** su un oggetto, `NotEmpty` controlla solo che non sia `nil`. Per richiedere almeno un
> elemento usa `NotEmptyCollection`.

## Stringhe

```pascal
RuleFor<string>('Name').Length(2, 50);
RuleFor<string>('Notes').MaxLength(500);
RuleFor<string>('VatNumber').Matches('^\d{11}$');
RuleFor<string>('Country').Equal('IT');
RuleFor<string>('Surname').StartsWithUpperCase;
```

| Metodo | È valido quando |
|---|---|
| `Length(Min, Max)` | la lunghezza è nei limiti, estremi inclusi |
| `MinLength(N)`, `MaxLength(N)` | la lunghezza è almeno / al massimo `N` |
| `Matches(Pattern)` | il testo corrisponde all'espressione regolare |
| `Equal(X)`, `NotEqual(X)` | il valore è uguale a / diverso da una stringa o un intero; distingue maiuscole e minuscole |
| `StartsWithUpperCase` | la prima lettera è maiuscola, oppure la stringa è vuota |

A `Matches` basta trovare il pattern in **un punto qualsiasi** del testo: usa `^` e `$` per
controllarlo tutto.

## Numeri

```pascal
RuleFor<Integer>('Age').GreaterThanOrEqual(18);
RuleFor<Currency>('Discount').InclusiveBetween(0, 100);
RuleFor<Currency>('CreditLimit').PrecisionScale(8, 2);
```

| Metodo | È valido quando |
|---|---|
| `GreaterThan(N)`, `GreaterThanOrEqual(N)` | il valore è maggiore di (o uguale a) `N` |
| `LessThan(N)`, `LessThanOrEqual(N)` | il valore è minore di (o uguale a) `N` |
| `InclusiveBetween(Min, Max)` | il valore è fra i limiti, estremi inclusi |
| `ExclusiveBetween(Min, Max)` | il valore è fra i limiti, estremi esclusi |
| `PrecisionScale(Precision, Scale)` | ha al massimo `Scale` cifre decimali e `Precision - Scale` cifre intere |

Funzionano con i tipi interi, `Single`, `Double` e `Currency`, ma i **limiti sono numeri interi**.
Per un limite decimale usa `Must`:

```pascal
RuleFor<Currency>('CreditLimit')
  .Must(
    function(Value: Currency): Boolean
    begin
      Result := Value >= 0.5;
    end,
    '{PropertyName} must be at least 0.50');
```

## Date

```pascal
RuleFor<TDateTime>('BirthDate').MustBeInPast;
RuleFor<TDateTime>('ContractEnd').MustBeInFuture(True); // vale anche oggi
```

`MustBeInPast` e `MustBeInFuture` confrontano i giorni e ignorano l'ora. Passa `True` per accettare
anche oggi. Il membro deve essere un `TDateTime`.

## E-mail e carte di credito

```pascal
RuleFor<string>('Email').EmailAddress(emStrict);
RuleFor<string>('AltEmail').EmailAddress(emStrict, True); // vuota è valida
RuleFor<string>('CardNumber').NotEmpty.CreditCard;
```

| Metodo | Controllo | Stringa vuota |
|---|---|---|
| `EmailAddress(emStrict)` | caratteri ammessi e struttura dell'indirizzo e del dominio | non valida |
| `EmailAddress(emStrict, True)` | lo stesso | valida |
| `EmailAddress` o `Email` | permissivo: una `@` seguita da un punto | non valida |
| `EmailWithAllowEmpty(Allow)` | come `EmailAddress(emStrict, Allow)` | dipende da `Allow` |
| `CreditCard` | cifra di controllo di Luhn; ignora spazi e trattini | valida |

## Enumerazioni

```pascal
RuleFor<TCustomerStatus>('Status').IsInEnum(TypeInfo(TCustomerStatus));
RuleFor<string>('StatusName').IsEnumName(TypeInfo(TCustomerStatus));
```

`IsInEnum` accetta un valore o un nome dell'enumerazione. `IsEnumName` accetta solo un nome, e non
distingue maiuscole e minuscole a meno di passare `True` come secondo parametro.

## Stringhe vuote

In Delphi le stringhe non possono essere `null`, quindi un campo facoltativo di solito è una stringa
vuota. Questi validatori la **rifiutano**: `Length` (con un minimo maggiore di 0),
`MinLength`, `Email` e, quasi sempre, `Matches`. Per un campo facoltativo usa una
[condizione](conditions.md).

## Tutto il resto

Usa `Must`, descritto in [Validatori personalizzati](custom-validators.md).

---

← [Il primo validatore](start.md) | [Indice](README.md) | [Condizioni](conditions.md) →
