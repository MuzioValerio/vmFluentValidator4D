{-----------------------------------------------------------------------------
 Project: FluentValidator - Test Suite
 Unit Name: Test.Engine.ThrowAndInclude
 Purpose: Test di ValidateAndThrow / EValidationException e di IncludeRules,
          compresa la combinazione di IncludeRules con i RuleSet.
-----------------------------------------------------------------------------}

unit Test.Engine.ThrowAndInclude;

interface

uses
  DUnitX.TestFramework,
  System.SysUtils,
  FluentValidator.Validators,
  FluentValidator,
  FluentValidator.Intf,
  Test.Fixtures;

type
  TTestThrowIncludeBase = class
  protected
    FValidator: TValidator<TPersona>;
    FPersona: TPersona;
    function Violate(const RuleSets: TArray<string>): string;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;
  end;

  [TestFixture]
  TTestValidateAndThrow = class(TTestThrowIncludeBase)
  public
    [Test] procedure EntitaValida_NessunaEccezione;
    [Test] procedure EntitaNonValida_EccezioneConErroriERisultato;
    [Test] procedure ConRuleSet_ConsideraSoloIlGruppo;
    [Test] procedure SoloAvvisi_SollevaComunque;
    [Test] procedure ViaInterfaccia_IRuleSetValidator_Solleva;
    [Test] procedure RaiseIfInvalid_ConIValidatorQualsiasi;
  end;

  [TestFixture]
  TTestIncludeRules = class(TTestThrowIncludeBase)
  private
    // Nome senza etichetta, Cognome in 'A'.
    function Incluso: IValidator<TPersona>;
  public
    [Test] procedure RegoleIncluse_NomiSenzaPrefisso_NellOrdine;
    [Test] procedure CodiceEGravita_Conservati;
    [Test] procedure FuoriGruppo_LeEtichetteDellInclusoValgono;
    [Test] procedure NelRuleSet_LeRegoleSenzaEtichettaPrendonoIlGruppo;
    [Test] procedure NelRuleSet_LeRegoleEtichettateTengonoIlProprio;
    [Test] procedure NelRuleSetConDefault_GiraAncheSenzaRichiesta;
    [Test] procedure InclusioneADuePassaggi_RispettaIRuleSet;
    [Test] procedure ValidatoreScrittoAMano_TrattatoComeSenzaEtichette;
    [Test] procedure StopGlobale_ConRegolaInclusaFallita_FermaLeSuccessive;
    [Test] procedure ValidatoreNil_SollevaEccezione;
  end;

implementation

type
  // IValidator<T> scritto a mano, in stile 1.0.
  TPersonaValidatorAMano = class(TInterfacedObject, IValidator<TPersona>)
  public
    function Validate(Entity: TPersona): IValidationResult;
  end;

{ TPersonaValidatorAMano }

function TPersonaValidatorAMano.Validate(Entity: TPersona): IValidationResult;
begin
  Result := TValidationResult.Create;
  Result.AddError('AMano', 'x');
end;

{ TTestThrowIncludeBase }

procedure TTestThrowIncludeBase.Setup;
begin
  FValidator := TValidator<TPersona>.Create;
  FPersona := TPersona.Create;
end;

procedure TTestThrowIncludeBase.TearDown;
begin
  FPersona.Free;
  FValidator.Free;
end;

function TTestThrowIncludeBase.Violate(const RuleSets: TArray<string>): string;
var
  Errore: IValidationError;
begin
  Result := '';
  for Errore in FValidator.Validate(FPersona, RuleSets).Errors do
  begin
    if Result <> '' then
      Result := Result + ',';
    Result := Result + Errore.PropertyName;
  end;
end;

{ TTestValidateAndThrow }

procedure TTestValidateAndThrow.EntitaValida_NessunaEccezione;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty;
  FPersona.Nome := 'Mario';
  Assert.WillNotRaise(procedure begin FValidator.ValidateAndThrow(FPersona); end);
end;

procedure TTestValidateAndThrow.EntitaNonValida_EccezioneConErroriERisultato;
var
  Sollevata: Boolean;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.WithErrorCode('N1');
  FValidator.RuleFor<string>('Cognome').NotEmpty;
  Sollevata := False;
  try
    FValidator.ValidateAndThrow(FPersona);
  except
    on E: EValidationException do
    begin
      Sollevata := True;
      Assert.AreEqual('Validation failed:' + sLineBreak +
        ' - Nome: Nome must not be empty' + sLineBreak +
        ' - Cognome: Cognome must not be empty', E.Message);
      Assert.AreEqual(2, Integer(Length(E.ValidationResult.Errors)));
      Assert.AreEqual('N1', TValidationError.CodeOf(E.ValidationResult.Errors[0]));
    end;
  end;
  Assert.IsTrue(Sollevata);
end;

procedure TTestValidateAndThrow.ConRuleSet_ConsideraSoloIlGruppo;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty;
  FValidator.RuleSet('A',
    procedure begin FValidator.RuleFor<string>('Cognome').NotEmpty; end);
  FPersona.Cognome := 'Rossi';
  Assert.WillNotRaise(procedure begin FValidator.ValidateAndThrow(FPersona, ['A']); end);
  Assert.WillRaise(
    procedure begin FValidator.ValidateAndThrow(FPersona, ['A', 'default']); end,
    EValidationException);
end;

procedure TTestValidateAndThrow.SoloAvvisi_SollevaComunque;
begin
  // Coerente con IsValid, che non guarda la gravita'.
  FValidator.RuleFor<string>('Nome').NotEmpty.WithSeverity(svWarning);
  Assert.WillRaise(
    procedure begin FValidator.ValidateAndThrow(FPersona); end, EValidationException);
end;

procedure TTestValidateAndThrow.ViaInterfaccia_IRuleSetValidator_Solleva;
var
  V: TValidator<TPersona>;
  Intf: IRuleSetValidator<TPersona>;
begin
  V := TValidator<TPersona>.Create;
  Intf := V;
  V.RuleFor<string>('Nome').NotEmpty;
  Assert.WillRaise(
    procedure begin Intf.ValidateAndThrow(FPersona); end, EValidationException);
end;

procedure TTestValidateAndThrow.RaiseIfInvalid_ConIValidatorQualsiasi;
var
  Intf: IValidator<TPersona>;
begin
  Intf := TPersonaValidatorAMano.Create;
  Assert.WillRaise(
    procedure begin EValidationException.RaiseIfInvalid(Intf.Validate(FPersona)); end,
    EValidationException);
end;

{ TTestIncludeRules }

function TTestIncludeRules.Incluso: IValidator<TPersona>;
var
  V: TValidator<TPersona>;
begin
  V := TValidator<TPersona>.Create;
  V.RuleFor<string>('Nome').NotEmpty;
  V.RuleSet('A', procedure begin V.RuleFor<string>('Cognome').NotEmpty; end);
  Result := V;
end;

procedure TTestIncludeRules.RegoleIncluse_NomiSenzaPrefisso_NellOrdine;
begin
  FValidator.IncludeRules(Incluso);
  FValidator.RuleFor<string>('Email').NotEmpty;
  Assert.AreEqual('Nome,Email', Violate([]));
end;

procedure TTestIncludeRules.CodiceEGravita_Conservati;
var
  V: TValidator<TPersona>;
  Errore: IValidationError;
begin
  V := TValidator<TPersona>.Create;
  V.RuleFor<string>('Nome').NotEmpty.WithErrorCode('N1').WithSeverity(svWarning);
  FValidator.IncludeRules(V);
  Errore := FValidator.Validate(FPersona).Errors[0];
  Assert.AreEqual('N1', TValidationError.CodeOf(Errore));
  Assert.IsTrue(Errore.Severity = svWarning);
end;

procedure TTestIncludeRules.FuoriGruppo_LeEtichetteDellInclusoValgono;
begin
  FValidator.IncludeRules(Incluso);
  Assert.AreEqual('Nome', Violate([]));
  Assert.AreEqual('Cognome', Violate(['A']));
  Assert.AreEqual('Nome,Cognome', Violate(['A', 'default']));
  Assert.AreEqual('Nome,Cognome', Violate(['*']));
  Assert.AreEqual('', Violate(['B']));
end;

procedure TTestIncludeRules.NelRuleSet_LeRegoleSenzaEtichettaPrendonoIlGruppo;
begin
  FValidator.RuleSet('B', procedure begin FValidator.IncludeRules(Incluso); end);
  Assert.AreEqual('Nome', Violate(['B']));
  Assert.AreEqual('Nome', Violate(['B', 'default']));
  Assert.AreEqual('', Violate([]));
  Assert.AreEqual('', Violate(['default']));
end;

procedure TTestIncludeRules.NelRuleSet_LeRegoleEtichettateTengonoIlProprio;
begin
  // Come per i RuleSet annidati: vale il nome piu' interno.
  FValidator.RuleSet('B', procedure begin FValidator.IncludeRules(Incluso); end);
  Assert.AreEqual('Cognome', Violate(['A']));
  Assert.AreEqual('Nome,Cognome', Violate(['A', 'B']));
  Assert.AreEqual('Nome,Cognome', Violate(['*']));
end;

procedure TTestIncludeRules.NelRuleSetConDefault_GiraAncheSenzaRichiesta;
begin
  FValidator.RuleSet('default,B', procedure begin FValidator.IncludeRules(Incluso); end);
  Assert.AreEqual('Nome', Violate([]));
  Assert.AreEqual('Nome', Violate(['B']));
end;

procedure TTestIncludeRules.InclusioneADuePassaggi_RispettaIRuleSet;
var
  Medio: TValidator<TPersona>;
begin
  Medio := TValidator<TPersona>.Create;
  Medio.IncludeRules(Incluso);
  FValidator.RuleSet('B', procedure begin FValidator.IncludeRules(Medio); end);
  Assert.AreEqual('Nome', Violate(['B']));
  Assert.AreEqual('Cognome', Violate(['A']));
  Assert.AreEqual('', Violate([]));
end;

procedure TTestIncludeRules.ValidatoreScrittoAMano_TrattatoComeSenzaEtichette;
begin
  FValidator.IncludeRules(TPersonaValidatorAMano.Create);
  Assert.AreEqual('AMano', Violate([]));
  Assert.AreEqual('AMano', Violate(['*']));
  Assert.AreEqual('', Violate(['B']));
end;

procedure TTestIncludeRules.StopGlobale_ConRegolaInclusaFallita_FermaLeSuccessive;
begin
  FValidator.StopOnFirstFailure;
  FValidator.IncludeRules(Incluso);
  FValidator.RuleFor<string>('Email').NotEmpty;
  Assert.AreEqual('Nome', Violate([]));
end;

procedure TTestIncludeRules.ValidatoreNil_SollevaEccezione;
begin
  Assert.WillRaise(
    procedure begin FValidator.IncludeRules(nil); end, EArgumentNilException);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestValidateAndThrow);
  TDUnitX.RegisterTestFixture(TTestIncludeRules);

end.
