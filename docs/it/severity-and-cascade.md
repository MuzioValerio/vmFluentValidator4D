# Gravità, cascata ed eccezioni

🇬🇧 [This page in English](../en/severity-and-cascade.md)

## Gravità

`WithSeverity` segna come avviso il validatore scritto subito prima:

```pascal
RuleFor<string>('Notes').MaxLength(500).WithSeverity(svWarning);
```

> **Anche un avviso rende il risultato non valido.** `IsValid` è `False` appena c'è un errore, di
> qualunque gravità. Per lasciar passare gli avvisi, guarda `Severity`:

```pascal
HasBlockingErrors := False;
for Error in Res.Errors do
  if Error.Severity = svError then
    HasBlockingErrors := True;
```

## Cascata

Di norma girano tutti i validatori, quindi un indirizzo e-mail vuoto dà due errori.
`Cascade(cmStop)` ferma la regola al primo:

```pascal
RuleFor<string>('Email')
  .Cascade(cmStop)
  .NotEmpty
  .EmailAddress(emStrict);
```

Chiamato sul validatore, si ferma alla prima **regola** che fallisce:

```pascal
Cascade(cmStop);
RuleFor<string>('Name').NotEmpty;
RuleFor<string>('Email').NotEmpty;
```

`StopOnFirstFailure` è un modo più breve di scrivere `Cascade(cmStop)`, in entrambi i casi.
Quando una regola si ferma, non gira nemmeno il suo validatore figlio (`SetValidator`); in un
`RuleForEach`, invece, il validatore figlio di ogni elemento gira sempre.

## `ValidateAndThrow`

Solleva `EValidationException` se ci sono errori. Il messaggio li elenca, e `ValidationResult`
contiene il risultato completo:

```pascal
var
  Validator: IRuleSetValidator<TCustomer>;
begin
  Validator := TCustomerValidator.Create;
  try
    Validator.ValidateAndThrow(Customer);
  except
    on E: EValidationException do
      Writeln(E.Message, ' (', Length(E.ValidationResult.Errors), ')');
  end;
end;
```

Come secondo parametro puoi passare i [RuleSet](rulesets.md). L'eccezione scatta anche per i soli
avvisi.

`ValidateAndThrow` è disponibile su `TValidator<T>` e `IRuleSetValidator<T>`. Con un `IValidator<T>`
scrivi:

```pascal
EValidationException.RaiseIfInvalid(Validator.Validate(Customer));
```

---

← [Nomi e codici d'errore](names-and-codes.md) | [Indice](README.md) | [Per chi viene da FluentValidation .NET](coming-from-dotnet.md) →
