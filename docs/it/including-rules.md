# Includere regole

🇬🇧 [This page in English](../en/including-rules.md)

`IncludeRules` aggiunge le regole di un altro validatore **della stessa entità**. Serve per dividere
un validatore lungo o per condividere un gruppo di regole:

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

- Le regole girano nel punto in cui è scritto `IncludeRules`, e i loro errori non hanno prefisso.
- Il validatore incluso mantiene il proprio `PreValidate` e la propria cascata globale.

## Con i RuleSet

Dentro un [RuleSet](rulesets.md), le regole incluse appartengono a quel RuleSet:

```pascal
RuleSet('Contacts',
  procedure
  begin
    IncludeRules(TContactRules.Create);
  end);
```

Le regole incluse che hanno già un RuleSet mantengono il proprio.

> In .NET il metodo si chiama `Include`. In Delphi quel nome nasconderebbe la procedura standard
> `Include` per gli insiemi dentro ogni validatore.

---

← [Oggetti nidificati e collezioni](collections.md) | [Indice](README.md) | [RuleSet](rulesets.md) →
