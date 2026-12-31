# RuleSet

🇬🇧 [This page in English](../en/rulesets.md)

Un RuleSet è un gruppo di regole con un nome, che gira solo quando lo chiedi. La stessa entità può
così avere controlli diversi in inserimento e in aggiornamento:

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

## Scegliere che cosa eseguire

Dichiara la variabile come `IRuleSetValidator<T>`:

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

| Chiamata | Regole eseguite |
|---|---|
| `Validate(Customer)` | solo quelle fuori da ogni RuleSet |
| `Validate(Customer, ['Insert'])` | solo quelle in `Insert` |
| `Validate(Customer, ['Insert', TRuleSets.Default])` | quelle in `Insert` e quelle fuori da ogni RuleSet |
| `Validate(Customer, [TRuleSets.All])` | tutte |

`TRuleSets.Default` vale `'default'` e `TRuleSets.All` vale `'*'`. I nomi non distinguono maiuscole e
minuscole.

## Una regola in più RuleSet

```pascal
RuleSet('Insert,Update',
  procedure
  begin
    RuleFor<string>('Email').NotEmpty;
  end);
```

Se li chiedi entrambi, la regola gira una volta sola.

## Validatori figli

I validatori collegati con `SetValidator` ricevono la stessa richiesta del padre. Con `['Insert']`
girano solo le regole del figlio che stanno in un RuleSet chiamato `Insert`. Perché il figlio venga
validato, deve girare anche la regola del padre che contiene `SetValidator`.

## Attenzione ai nomi

Un nome inesistente **non** è un errore: non gira nessuna regola e il risultato è valido. Dichiarare
i nomi come costanti evita gli errori di battitura:

```pascal
const
  RS_INSERT = 'Insert';
  RS_UPDATE = 'Update';
```

---

← [Includere regole](including-rules.md) | [Indice](README.md) | [Messaggi e lingue](localization.md) →
