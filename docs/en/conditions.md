# Conditions

🇮🇹 [Questa pagina in italiano](../it/conditions.md)

`When` runs the validators that follow it only if a condition is true. The function receives the
whole entity:

```pascal
RuleFor<string>('VatNumber')
  .When(
    function(C: TCustomer): Boolean
    begin
      Result := C.IsCompany;
    end)
  .NotEmpty
  .Length(11, 11);
```

`Unless` is the opposite:

```pascal
RuleFor<string>('Surname')
  .Unless(
    function(C: TCustomer): Boolean
    begin
      Result := C.IsCompany;
    end)
  .NotEmpty;
```

## The order matters

- **The condition goes before the validators it controls.** In `.NotEmpty.When(...)` the condition
  has no effect on `NotEmpty`. This is different from .NET.
- **It stays active until the next condition or the end of the chain.** A second `When` or `Unless`
  replaces the first for the validators that follow it; the two are not combined. To add a rule without the condition, write another
  `RuleFor` for the same member:

```pascal
RuleFor<string>('VatNumber').MaxLength(11);   // always runs

RuleFor<string>('VatNumber')
  .When(
    function(C: TCustomer): Boolean
    begin
      Result := C.IsCompany;
    end)
  .NotEmpty;                                  // only for companies
```

## Nested objects and collections

- The condition also controls `SetValidator`: when it is false, the child validator does not run.
  In versions 1.0 and 1.1 the child always ran.
- In a [`RuleForEach`](collections.md) the condition receives the parent entity, not the single
  element.

## Conditions known when the validator is created

If the choice does not depend on the entity, a plain `if` in the constructor is enough:

```pascal
if RequireAddress then
  RuleFor<TAddress>('Address').NotNull;
```

To choose between groups of rules at validation time, see [RuleSets](rulesets.md).

---

← [Built-in validators](built-in-validators.md) | [Contents](README.md) | [Custom validators](custom-validators.md) →
