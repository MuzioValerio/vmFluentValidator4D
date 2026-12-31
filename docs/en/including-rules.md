# Including rules

🇮🇹 [Questa pagina in italiano](../it/including-rules.md)

`IncludeRules` adds the rules of another validator **for the same entity**. It is useful to split a
long validator or to share a group of rules:

```pascal
type
  TContactRules = class(TValidator<TCustomer>)
  public
    constructor Create;
  end;

  TCustomerValidator = class(TValidator<TCustomer>)
  public
    constructor Create;
  end;

implementation

constructor TContactRules.Create;
begin
  inherited Create;
  RuleFor<string>('Email').NotEmpty.EmailAddress(emStrict);
end;

constructor TCustomerValidator.Create;
begin
  inherited Create;
  IncludeRules(TContactRules.Create);
  RuleFor<string>('Name').NotEmpty;
end;
```

- The rules run at the point where `IncludeRules` is written, and their errors have no prefix.
- The included validator keeps its own `PreValidate` and its own global cascade.

## With RuleSets

Inside a [RuleSet](rulesets.md), the included rules belong to that RuleSet:

```pascal
RuleSet('Contacts',
  procedure
  begin
    IncludeRules(TContactRules.Create);
  end);
```

Included rules that already have a RuleSet keep their own.

> In .NET the method is called `Include`. In Delphi that name would hide the standard `Include`
> procedure for sets inside every validator.

---

← [Nested objects and collections](collections.md) | [Contents](README.md) | [RuleSets](rulesets.md) →
