# Nomi e codici d'errore

🇬🇧 [This page in English](../en/names-and-codes.md)

## `WithName`: il nome mostrato all'utente

```pascal
RuleFor<string>('VatNumber').NotEmpty.WithName('VAT number');
```

```
VAT number must not be empty
```

Cambia solo il messaggio. Il `PropertyName` dell'errore resta `VatNumber`, quindi puoi continuare a
usarlo per trovare il campo su una form.

## `OverridePropertyName`: il nome nell'errore

```pascal
RuleFor<string>('VatNumber').NotEmpty.OverridePropertyName('vat_number');
```

Il `PropertyName` dell'errore diventa `vat_number`. Serve quando il client conosce il campo con un
altro nome, per esempio in un'API JSON. Anche il messaggio usa il nome nuovo, a meno che ci sia un
`WithName`.

`WithName` e `OverridePropertyName` valgono per **tutti** i validatori della regola.

## `WithErrorCode`: un codice stabile

```pascal
RuleFor<string>('VatNumber')
  .NotEmpty.WithErrorCode('VAT_REQUIRED')
  .Length(11, 11).WithErrorCode('VAT_LENGTH');
```

Il codice vale per il validatore scritto **subito prima** e non dipende dalla lingua. Si legge con
`TValidationError.CodeOf`:

```pascal
for Error in Res.Errors do
  Writeln(TValidationError.CodeOf(Error), ': ', Error.ErrorMessage);
```

Senza `WithErrorCode`, il codice è la chiave del messaggio: `NotEmpty`, `Length`, `Email` e così via.
È vuoto per gli errori aggiunti a mano con `AddError`.

---

← [Messaggi e lingue](localization.md) | [Indice](README.md) | [Gravità, cascata ed eccezioni](severity-and-cascade.md) →
