# Names and error codes

🇮🇹 [Questa pagina in italiano](../it/names-and-codes.md)

## `WithName`: the name shown to the user

```pascal
RuleFor<string>('VatNumber').NotEmpty.WithName('VAT number');
```

```
VAT number must not be empty
```

Only the message changes. The `PropertyName` of the error is still `VatNumber`, so you can go on
using it to find the field on a form.

## `OverridePropertyName`: the name in the error

```pascal
RuleFor<string>('VatNumber').NotEmpty.OverridePropertyName('vat_number');
```

The `PropertyName` of the error becomes `vat_number`. It is useful when the client knows the field
by another name, for example in a JSON API. The message uses the new name too, unless there is a
`WithName`.

`WithName` and `OverridePropertyName` apply to **every** validator of the rule.

## `WithErrorCode`: a stable code

```pascal
RuleFor<string>('VatNumber')
  .NotEmpty.WithErrorCode('VAT_REQUIRED')
  .Length(11, 11).WithErrorCode('VAT_LENGTH');
```

The code applies to the validator **just before** it and does not depend on the language. Read it
with `TValidationError.CodeOf`:

```pascal
for Error in Res.Errors do
  Writeln(TValidationError.CodeOf(Error), ': ', Error.ErrorMessage);
```

Without `WithErrorCode`, the code is the message key: `NotEmpty`, `Length`, `Email`, and so on. It is
empty for errors added by hand with `AddError`.

---

← [Messages and languages](localization.md) | [Contents](README.md) | [Severity, cascade and exceptions](severity-and-cascade.md) →
