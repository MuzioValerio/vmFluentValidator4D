# Built-in validators

🇮🇹 [Questa pagina in italiano](../it/built-in-validators.md)

Every method below follows `RuleFor` and can be chained with the others. The default messages are in
English; see [Messages and languages](localization.md) to change them.

## Presence

```pascal
RuleFor<string>('Name').NotEmpty;
RuleFor<TAddress>('Address').NotNull;
RuleFor<TArray<string>>('Tags').NotEmptyCollection;
```

| Method | Valid when |
|---|---|
| `NotNull` / `Null` | the value is / is not assigned. Mostly useful for objects |
| `NotEmpty` | the string contains something other than spaces, the number is not 0, the object is not `nil` |
| `Empty` | the opposite of `NotEmpty` |
| `NotEmptyCollection` | the array, list or dictionary has at least one element |

> **Lists:** on an object, `NotEmpty` only checks that it is not `nil`. To require at least one
> element use `NotEmptyCollection`.

## Strings

```pascal
RuleFor<string>('Name').Length(2, 50);
RuleFor<string>('Notes').MaxLength(500);
RuleFor<string>('VatNumber').Matches('^\d{11}$');
RuleFor<string>('Country').Equal('IT');
RuleFor<string>('Surname').StartsWithUpperCase;
```

| Method | Valid when |
|---|---|
| `Length(Min, Max)` | the length is within the limits, inclusive |
| `MinLength(N)`, `MaxLength(N)` | the length is at least / at most `N` |
| `Matches(Pattern)` | the text matches the regular expression |
| `Equal(X)`, `NotEqual(X)` | the value is equal to / different from a string or an integer; case-sensitive |
| `StartsWithUpperCase` | the first letter is uppercase, or the string is empty |

`Matches` succeeds if the pattern is found **anywhere** in the text: use `^` and `$` to check all of
it.

## Numbers

```pascal
RuleFor<Integer>('Age').GreaterThanOrEqual(18);
RuleFor<Currency>('Discount').InclusiveBetween(0, 100);
RuleFor<Currency>('CreditLimit').PrecisionScale(8, 2);
```

| Method | Valid when |
|---|---|
| `GreaterThan(N)`, `GreaterThanOrEqual(N)` | the value is greater than (or equal to) `N` |
| `LessThan(N)`, `LessThanOrEqual(N)` | the value is less than (or equal to) `N` |
| `InclusiveBetween(Min, Max)` | the value is between the limits, inclusive |
| `ExclusiveBetween(Min, Max)` | the value is between the limits, exclusive |
| `PrecisionScale(Precision, Scale)` | it has at most `Scale` decimal digits and `Precision - Scale` integer digits |

They work on integer types, `Single`, `Double` and `Currency`, but the **limits are integers**. For
a decimal limit use `Must`:

```pascal
RuleFor<Currency>('CreditLimit')
  .Must(
    function(Value: Currency): Boolean
    begin
      Result := Value >= 0.5;
    end,
    '{PropertyName} must be at least 0.50');
```

## Dates

```pascal
RuleFor<TDateTime>('BirthDate').MustBeInPast;
RuleFor<TDateTime>('ContractEnd').MustBeInFuture(True); // today is valid too
```

`MustBeInPast` and `MustBeInFuture` compare days and ignore the time. Pass `True` to accept today as
well. The member must be a `TDateTime`.

## E-mail and credit cards

```pascal
RuleFor<string>('Email').EmailAddress(emStrict);
RuleFor<string>('AltEmail').EmailAddress(emStrict, True); // empty is valid
RuleFor<string>('CardNumber').NotEmpty.CreditCard;
```

| Method | Check | Empty string |
|---|---|---|
| `EmailAddress(emStrict)` | allowed characters and structure of the address and of the domain | not valid |
| `EmailAddress(emStrict, True)` | same | valid |
| `EmailAddress` or `Email` | permissive: an `@` followed by a dot | not valid |
| `EmailWithAllowEmpty(Allow)` | same as `EmailAddress(emStrict, Allow)` | depends on `Allow` |
| `CreditCard` | Luhn check digit; ignores spaces and dashes | valid |

## Enumerations

```pascal
RuleFor<TCustomerStatus>('Status').IsInEnum(TypeInfo(TCustomerStatus));
RuleFor<string>('StatusName').IsEnumName(TypeInfo(TCustomerStatus));
```

`IsInEnum` accepts a value or a name of the enumeration. `IsEnumName` accepts only a name, and
ignores case unless you pass `True` as the second parameter.

## Empty strings

Delphi has no `null` strings, so an optional field is usually an empty string. These validators
**reject** it: `Length` (with a minimum above 0), `MinLength`, `Email` and, in most cases,
`Matches`. For an optional field use a [condition](conditions.md).

## Anything else

Use `Must`, described in [Custom validators](custom-validators.md).

---

← [Your first validator](start.md) | [Contents](README.md) | [Conditions](conditions.md) →
