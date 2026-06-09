---
name: angular-forms
description: Implementiert Angular Reactive Forms mit FormBuilder, synchronen und asynchronen Validatoren, barrierefreier Fehleranzeige und FormArrays für dynamische Felder. Verwenden wenn ein neues Formular erstellt werden soll, Validierungslogik implementiert wird, Fehleranzeige gestaltet wird oder ein FormArray für dynamische Listen benötigt wird.
disable-model-invocation: true
---

# Angular Forms (Reactive Forms)

## Grundgerüst

```typescript
import { Component, inject } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';

@Component({
  standalone: true,
  imports: [ReactiveFormsModule],
  templateUrl: './member-form.component.html',
})
export class MemberFormComponent {
  private fb = inject(FormBuilder);

  form = this.fb.group({
    firstName: ['', [Validators.required, Validators.minLength(2)]],
    lastName:  ['', [Validators.required, Validators.minLength(2)]],
    email:     ['', [Validators.required, Validators.email]],
    phone:     ['', phoneValidator],         // Custom Validator
    memberSince: [new Date(), Validators.required],
  });

  onSubmit() {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    // form.getRawValue() hat vollständige Typisierung
    const value = this.form.getRawValue();
  }
}
```

## Custom Validator

```typescript
import { AbstractControl, ValidationErrors, ValidatorFn } from '@angular/forms';

export const phoneValidator: ValidatorFn = (control: AbstractControl): ValidationErrors | null => {
  const value = control.value as string;
  if (!value) return null; // Leer ist ok (required separat prüfen)
  return /^\+?[\d\s\-()]{7,}$/.test(value) ? null : { invalidPhone: true };
};
```

Async Validator (z.B. E-Mail-Eindeutigkeit prüfen):
```typescript
import { AsyncValidatorFn } from '@angular/forms';
import { debounceTime, distinctUntilChanged, map, switchMap } from 'rxjs';

export const uniqueEmailValidator = (memberService: MemberService): AsyncValidatorFn =>
  (control) => control.valueChanges.pipe(
    debounceTime(300),
    distinctUntilChanged(),
    switchMap(email => memberService.checkEmailExists(email)),
    map(exists => exists ? { emailTaken: true } : null),
  );
```

## Fehleranzeige (barrierefrei)

```html
<div class="form-field">
  <label for="email">E-Mail-Adresse *</label>
  <input
    id="email"
    type="email"
    formControlName="email"
    [attr.aria-invalid]="email.invalid && email.touched"
    [attr.aria-describedby]="email.invalid && email.touched ? 'email-error' : null"
    autocomplete="email"
  />
  @if (email.invalid && email.touched) {
    <span id="email-error" class="form-error" role="alert">
      @if (email.hasError('required')) { E-Mail-Adresse ist erforderlich. }
      @if (email.hasError('email')) { Bitte eine gültige E-Mail-Adresse eingeben. }
      @if (email.hasError('emailTaken')) { Diese E-Mail-Adresse ist bereits vergeben. }
    </span>
  }
</div>
```

Getter für sauberen Template-Zugriff:
```typescript
get email() { return this.form.controls.email; }
```

## FormArray (dynamische Felder)

Beispiel: Mehrere Telefonnummern:
```typescript
phones = this.fb.array([this.fb.control('', phoneValidator)]);

addPhone() {
  this.phones.push(this.fb.control('', phoneValidator));
}
removePhone(index: number) {
  this.phones.removeAt(index);
}
```

```html
<fieldset>
  <legend>Telefonnummern</legend>
  @for (phone of phones.controls; track $index) {
    <div>
      <label [for]="'phone-' + $index">Telefon {{ $index + 1 }}</label>
      <input [id]="'phone-' + $index" [formControl]="phone" type="tel" />
      <button type="button" (click)="removePhone($index)" [attr.aria-label]="'Telefon ' + ($index + 1) + ' entfernen'">
        Entfernen
      </button>
    </div>
  }
  <button type="button" (click)="addPhone()">Telefonnummer hinzufügen</button>
</fieldset>
```

## SCSS-Muster für Formulare

```scss
.form-field {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  margin-bottom: 1rem;

  label { font-weight: 500; }

  input, select, textarea {
    border: 1px solid var(--color-border);
    border-radius: 4px;
    padding: 0.5rem 0.75rem;
    font-size: 1rem;

    &[aria-invalid="true"] { border-color: #dc2626; }
    &:focus { outline: 3px solid var(--color-primary); outline-offset: 1px; }
  }
}

.form-error {
  color: #dc2626;
  font-size: 0.875rem;
}
```

## Checkliste für jedes neue Formular

```
- [ ] ReactiveFormsModule importiert
- [ ] Alle Felder mit Validatoren versehen
- [ ] Pflichtfelder im Label mit * markiert und aria-required gesetzt
- [ ] Fehlermeldungen mit aria-describedby + role="alert" verknüpft
- [ ] onSubmit prüft form.invalid und markAllAsTouched()
- [ ] Formular-Reset nach erfolgreichem Submit
- [ ] Unit-Test für Validierungslogik geschrieben
```
