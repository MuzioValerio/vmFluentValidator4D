# Installation

🇮🇹 [Questa pagina in italiano](../it/installation.md)

vmFluentValidator needs only the Delphi RTL. Delphi 10.4 Sydney is the declared minimum; the
versions actually tested are listed in the [main README](../../README.md#delphi-versions).

## From source (recommended)

1. Download or clone the repository.
2. Add these two folders to your project's *search path*
   (**Project > Options > Delphi Compiler > Search path**):

   ```
   <repo>\src
   <repo>\src\Validators
   ```

3. Add the units to your `uses` clause:

```pascal
uses
  FluentValidator, FluentValidator.Intf, FluentValidator.Validators;
```

| Unit | What you need it for |
|---|---|
| `FluentValidator` | `TValidator<T>`, `EValidationException`, `TValidationError` |
| `FluentValidator.Intf` | interfaces, `TRuleSets`, `svWarning`, `cmStop`, `emStrict` |
| `FluentValidator.Validators` | all built-in validators and the Italian messages |
| `FluentValidator.Messages` | only to change language or read message keys |

## As a runtime package (optional)

Open `Packages\vmFluentValidator.dproj` and choose **Build**. The result is a runtime-only
package: it has nothing to install in the IDE. The file name ends with the compiler version, for
example `vmFluentValidator370.bpl` for Delphi 13.

---

[Contents](README.md) | [Your first validator](start.md) →
