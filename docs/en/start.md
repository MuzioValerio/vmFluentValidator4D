# Your first validator

🇮🇹 [Questa pagina in italiano](../it/start.md)

## Define the rules

Derive a class from `TValidator<T>` and declare the rules in its constructor:

```pascal
type
  TCustomer = class
  public
    Name: string;
    Age: Integer;
    Email: string;
  end;

  TCustomerValidator = class(TValidator<TCustomer>)
  public
    constructor Create;
  end;

implementation

constructor TCustomerValidator.Create;
begin
  inherited Create;

  RuleFor<string>('Name').NotEmpty.Length(2, 50);
  RuleFor<Integer>('Age').InclusiveBetween(18, 120);
  RuleFor<string>('Email').NotEmpty.EmailAddress(emStrict);
end;
```

`RuleFor<string>('Name')` reads the field or property `Name` through RTTI:

- the type in angle brackets must match the type of the member;
- a wrong **name** raises as soon as the validator is created;
- a wrong **type** raises at the first validation.

## Validate

```pascal
var
  Validator: IValidator<TCustomer>;
  Res: IValidationResult;
  Error: IValidationError;
begin
  Validator := TCustomerValidator.Create;
  Res := Validator.Validate(Customer);

  if not Res.IsValid then
    for Error in Res.Errors do
      Writeln(Error.PropertyName, ': ', Error.ErrorMessage);
end;
```

With a one-letter name, age 0 and an incomplete address, the output is:

```
Name: Name must be between 2 and 50 characters long
Age: Age must be between 18 and 120 (inclusive)
Email: Email is not a valid email address
```

`Validate` never raises because of invalid data: it returns all the errors found. If you prefer an
exception, see [`ValidateAndThrow`](severity-and-cascade.md#validateandthrow).

## Who frees the validator

There are two styles. Do not mix them on the same object.

- **Interface variable** (`IValidator<T>`), as above: reference-counted, **do not** call `Free`.
- **Class variable** (`TValidator<T>`): you own the object and must free it. This style also lets
  you add rules without declaring a class:

```pascal
var V := TValidator<TCustomer>.Create;
try
  V.RuleFor<string>('Name').NotEmpty;
  V.StopOnFirstFailure;
  Res := V.Validate(Customer);
finally
  V.Free;
end;
```

## Computed values

When the value is not a member of the class, pass a function that returns it:

```pascal
RuleFor<string>('FullName',
  function(C: TCustomer): string
  begin
    Result := Trim(C.Name + ' ' + C.Surname);
  end)
  .MaxLength(80);
```

## Entities that can be nil

Override the protected method `PreValidate`. It runs before the rules; returning `False` stops the
validation and returns the result as it is:

```pascal
function TCustomerValidator.PreValidate(Entity: TCustomer;
  AResult: IValidationResult): Boolean;
begin
  Result := Entity <> nil;
  if not Result then
    AResult.AddError('Customer', 'Customer cannot be nil');
end;
```

---

← [Installation](installation.md) | [Contents](README.md) | [Built-in validators](built-in-validators.md) →
