# RuleSets

🇮🇹 [Questa pagina in italiano](../it/rulesets.md)

A RuleSet is a named group of rules that runs only when you ask for it. The same entity can then
have different checks when it is inserted and when it is updated:

```pascal
RuleFor<string>('Name').NotEmpty;

RuleSet('Insert',
  procedure
  begin
    RuleFor<string>('VatNumber').NotEmpty.Length(11, 11);
  end);

RuleSet('Update',
  procedure
  begin
    RuleFor<Integer>('Id').GreaterThan(0);
  end);
```

## Choose what to run

Declare the variable as `IRuleSetValidator<T>`:

```pascal
var
  Validator: IRuleSetValidator<TCustomer>;
begin
  Validator := TCustomerValidator.Create;

  Res := Validator.Validate(Customer);
  Res := Validator.Validate(Customer, ['Insert']);
  Res := Validator.Validate(Customer, ['Insert', TRuleSets.Default]);
  Res := Validator.Validate(Customer, [TRuleSets.All]);
end;
```

| Call | Rules that run |
|---|---|
| `Validate(Customer)` | only those outside every RuleSet |
| `Validate(Customer, ['Insert'])` | only those in `Insert` |
| `Validate(Customer, ['Insert', TRuleSets.Default])` | those in `Insert` and those outside every RuleSet |
| `Validate(Customer, [TRuleSets.All])` | all |

`TRuleSets.Default` is `'default'` and `TRuleSets.All` is `'*'`. Names are not case-sensitive.

## One rule in several RuleSets

```pascal
RuleSet('Insert,Update',
  procedure
  begin
    RuleFor<string>('Email').NotEmpty;
  end);
```

If you ask for both, the rule runs only once.

## Child validators

Validators attached with `SetValidator` receive the same request as the parent. With `['Insert']`
only the child rules in a RuleSet called `Insert` run. For the child to be validated, the parent
rule that contains `SetValidator` must run too.

## Beware of names

A name that does not exist is **not** an error: no rule runs and the result is valid. Declaring the
names as constants avoids typing mistakes:

```pascal
const
  RS_INSERT = 'Insert';
  RS_UPDATE = 'Update';
```

---

← [Including rules](including-rules.md) | [Contents](README.md) | [Messages and languages](localization.md) →
