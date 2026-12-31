# Nested objects and collections

🇮🇹 [Questa pagina in italiano](../it/collections.md)

## Nested objects

Write a validator for the child class:

```pascal
type
  TAddressValidator = class(TValidator<TAddress>)
  public
    constructor Create;
  end;

implementation

constructor TAddressValidator.Create;
begin
  inherited Create;
  RuleFor<string>('City').NotEmpty;
  RuleFor<string>('PostCode').NotEmpty;
end;
```

and attach it to the parent rule with `SetValidator`:

```pascal
RuleFor<TAddress>('Address')
  .NotNull
  .SetValidator(TAddressValidator.Create);
```

The errors of the child carry the name of the parent property:

```
Address.PostCode: PostCode must not be empty
```

If the object is `nil` the child validator is skipped without errors. Add `NotNull`, as above, when
the object is mandatory.

## Collections

`RuleForEach` applies the rules to every element of a list:

```pascal
RuleForEach<TOrder>('Orders',
  function(C: TCustomer): TEnumerable<TOrder>
  begin
    Result := C.Orders;
  end)
  .SetValidator(TOrderValidator.Create);
```

The errors report the position, starting from 0:

```
Orders[1].Code: Code must not be empty
```

For simple elements, write the validators directly in the chain:

```pascal
RuleForEach<string>('Phones',
  function(C: TCustomer): TEnumerable<string>
  begin
    Result := C.Phones;
  end)
  .NotEmpty
  .MaxLength(20);
```

- The function must return a `TEnumerable<T>`, such as `TList<T>` or `TObjectList<T>`. Arrays are
  not supported.
- An empty or `nil` list produces no errors. To require at least one element, add a rule with
  [`NotEmptyCollection`](built-in-validators.md#presence).
- `StopOnFirstFailure` stops the checks on the current element, not on the whole list.

---

← [Custom validators](custom-validators.md) | [Contents](README.md) | [Including rules](including-rules.md) →
