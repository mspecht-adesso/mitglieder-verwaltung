---
name: angular-testing
description: Implementiert Angular-Tests mit TestBed für Standalone Components, Component Harnesses, HttpClientTestingModule, Signal-Tests und Barrierefreiheitsprüfung mit axe. Verwenden wenn eine neue Komponente getestet werden soll, HTTP-Calls in Tests gemockt werden, Signals oder Formulare getestet werden oder Barrierefreiheit automatisch geprüft werden soll.
disable-model-invocation: true
---

# Angular Testing

## TestBed-Grundgerüst (Standalone Component)

```typescript
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideHttpClientTesting } from '@angular/common/http/testing';
import { MemberListComponent } from './member-list.component';
import { MemberStoreService } from '../../core/services/member-store.service';

describe('MemberListComponent', () => {
  let component: MemberListComponent;
  let fixture: ComponentFixture<MemberListComponent>;
  let store: jasmine.SpyObj<MemberStoreService>;

  beforeEach(async () => {
    store = jasmine.createSpyObj('MemberStoreService', ['loadMembers', 'selectMember'], {
      members: signal([mockMember]),
      isLoading: signal(false),
    });

    await TestBed.configureTestingModule({
      imports: [MemberListComponent],
      providers: [
        { provide: MemberStoreService, useValue: store },
        provideHttpClientTesting(),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(MemberListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should display members', () => {
    // Arrange — bereits in beforeEach (mockMember im Store)

    // Act
    const items = fixture.nativeElement.querySelectorAll('[data-testid="member-item"]');

    // Assert
    expect(items.length).toBe(1);
    expect(items[0].textContent).toContain('Mustermann');
  });
});
```

## Signals in Tests

```typescript
it('should update filtered count when search term changes', () => {
  // Arrange
  component['searchTerm'].set('');
  fixture.detectChanges();

  // Act
  component['searchTerm'].set('Muster');
  fixture.detectChanges();

  // Assert
  expect(component['filteredCount']()).toBe(1);
});
```

## HTTP-Calls mocken

```typescript
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { provideHttpClient } from '@angular/common/http';

describe('MemberService', () => {
  let service: MemberService;
  let httpMock: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [MemberService, provideHttpClient(), provideHttpClientTesting()],
    });
    service = TestBed.inject(MemberService);
    httpMock = TestBed.inject(HttpTestingController);
  });

  afterEach(() => httpMock.verify()); // Keine offenen Requests

  it('should load members', () => {
    // Arrange
    let result: Member[] | undefined;

    // Act
    service.getAll().subscribe(members => (result = members));
    const req = httpMock.expectOne('/api/v1/members');
    req.flush([mockMember]);

    // Assert
    expect(result).toEqual([mockMember]);
    expect(req.request.method).toBe('GET');
  });

  it('should handle 401 error', () => {
    service.getAll().subscribe({ error: err => expect(err.status).toBe(401) });
    httpMock.expectOne('/api/v1/members').flush(null, { status: 401, statusText: 'Unauthorized' });
  });
});
```

## Reactive Forms testen

```typescript
it('should be invalid when email is missing', () => {
  component.form.patchValue({ email: '' });
  expect(component.form.get('email')?.hasError('required')).toBeTrue();
});

it('should submit when form is valid', () => {
  const saveSpy = spyOn(component, 'onSubmit').and.callThrough();
  component.form.setValue({ firstName: 'Max', lastName: 'Muster', email: 'max@example.com' });
  fixture.nativeElement.querySelector('button[type="submit"]').click();
  expect(saveSpy).toHaveBeenCalled();
});
```

## Component Harnesses

```typescript
import { HarnessLoader } from '@angular/cdk/testing';
import { TestbedHarnessEnvironment } from '@angular/cdk/testing/testbed';
import { MatButtonHarness } from '@angular/material/button/testing';

let loader: HarnessLoader;
beforeEach(() => { loader = TestbedHarnessEnvironment.loader(fixture); });

it('should click save button', async () => {
  const btn = await loader.getHarness(MatButtonHarness.with({ text: 'Speichern' }));
  await btn.click();
  expect(saveSpy).toHaveBeenCalled();
});
```

## Barrierefreiheit mit axe

```bash
npm install --save-dev axe-core @axe-core/jasmine
```

```typescript
import { runAxe } from '@axe-core/jasmine';

it('should have no accessibility violations', async () => {
  fixture.detectChanges();
  const results = await runAxe(fixture.nativeElement);
  expect(results.violations).toEqual([]);
});
```

## Testdaten-Factories

```typescript
// src/app/testing/member.factory.ts
export function createMockMember(overrides: Partial<Member> = {}): Member {
  return {
    id: 'test-id-1',
    firstName: 'Max',
    lastName: 'Mustermann',
    email: 'max@example.com',
    isActive: true,
    memberSince: new Date('2020-01-01'),
    ...overrides,
  };
}
```

## Checkliste für jeden Komponenten-Test

```
- [ ] TestBed mit Standalone Component korrekt konfiguriert
- [ ] Services als SpyObj gemockt (nicht echte Instanzen)
- [ ] fixture.detectChanges() nach Zustandsänderungen
- [ ] httpMock.verify() in afterEach
- [ ] Mindestens ein Barrierefreiheits-Test (axe)
- [ ] Testdaten über Factory-Funktionen erstellt
```
