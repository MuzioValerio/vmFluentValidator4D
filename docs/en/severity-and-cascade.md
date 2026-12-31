# Severity, cascade and exceptions

🇮🇹 [Questa pagina in italiano](../it/severity-and-cascade.md)

## Severity

`WithSeverity` marks the validator just before it as a warning:

```pascal
RuleFor<string>('Notes').MaxLength(500).WithSeverity(svWarning);
```

> **A warning still makes the result invalid.** `IsValid` is `False` as soon as there is an error of
> any severity. To let warnings through, look at `Severity`:

```pascal
HasBlockingErrors := False;
for Error in Res.Errors do
  if Error.Severity = svError then
    HasBlockingErrors := True;
```

## Cascade

By default every validator runs, so an empty e-mail address gives two errors. `Cascade(cmStop)`
stops the rule at its first error:

```pascal
RuleFor<string>('Email')
  .Cascade(cmStop)
  .NotEmpty
  .EmailAddress(emStrict);
```

Called on the validator, it stops at the first **rule** that fails:

```pascal
Cascade(cmStop);
RuleFor<string>('Name').NotEmpty;
RuleFor<string>('Email').NotEmpty;
```

`StopOnFirstFailure` is a shorter way to write `Cascade(cmStop)`, in both cases. When a rule
stops, its child validator (`SetValidator`) does not run either; in a `RuleForEach`, instead, the
child validator of each element always runs.

## `ValidateAndThrow`

It raises `EValidationException` if there are errors. The message lists them, and
`ValidationResult` holds the full result:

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

You can pass the [RuleSets](rulesets.md) as the second parameter. Warnings raise the exception too.

`ValidateAndThrow` is available on `TValidator<T>` and `IRuleSetValidator<T>`. With an
`IValidator<T>` write:

```pascal
EValidationException.RaiseIfInvalid(Validator.Validate(Customer));
```

---

← [Names and error codes](names-and-codes.md) | [Contents](README.md) | [Coming from FluentValidation .NET](coming-from-dotnet.md) →
