# Custom validators

🇮🇹 [Questa pagina in italiano](../it/custom-validators.md)

## `Must`

`Must` takes a function that receives the value and returns `True` if it is valid, and the error
message:

```pascal
RuleFor<string>('Name')
  .Must(
    function(Value: string): Boolean
    begin
      Result := (Value = '') or not CharInSet(Value[1], ['0'..'9']);
    end,
    '{PropertyName} must not start with a digit');
```

If the message is empty, the default one is used.

## Reuse a check

Write a function that returns the predicate:

```pascal
function NoSpaces: TPredicate<string>;

implementation

function NoSpaces: TPredicate<string>;
begin
  Result :=
    function(Value: string): Boolean
    begin
      Result := not Value.Contains(' ');
    end;
end;
```

and use it in as many rules as you like:

```pascal
RuleFor<string>('VatNumber').Must(NoSpaces(), '{PropertyName} must not contain spaces');
```

## Checks across several fields

`RuleForObject` passes the whole entity to `Must`. The parameter is the name to report in the error:

```pascal
RuleForObject('ContractEnd')
  .Must(
    function(C: TCustomer): Boolean
    begin
      Result := C.ContractEnd >= C.ContractStart;
    end,
    '{PropertyName} must not be before the contract start');
```

## A validator class

For a check with its own message key and translations, derive a class from `TBaseValidator`:

```pascal
type
  TEvenNumberValidator = class(TBaseValidator)
  protected
    function GetMessageKey: string; override;
  public
    function IsValid(const Value: TValue): Boolean; override;
  end;

implementation

function TEvenNumberValidator.IsValid(const Value: TValue): Boolean;
begin
  Result := Value.IsOrdinal and (Value.AsOrdinal mod 2 = 0);
end;

function TEvenNumberValidator.GetMessageKey: string;
begin
  Result := 'EvenNumber';
end;
```

To call it from the chain like the built-in ones, it has to be added to the library itself. The
steps are in the [main README](../../README.md#writing-your-own-validator). In application code,
`Must` is usually enough.

---

← [Conditions](conditions.md) | [Contents](README.md) | [Nested objects and collections](collections.md) →
