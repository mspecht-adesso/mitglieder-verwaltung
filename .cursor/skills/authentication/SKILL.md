---
name: authentication
description: Implementiert JWT-basierte Authentifizierung für das Express-Backend (Login-Endpunkt, Middleware) und das Angular-Frontend (AuthService, HTTP-Interceptor, Route Guards). Verwenden wenn Authentifizierung eingerichtet werden soll, ein neuer Route Guard benötigt wird, der Login-/Logout-Flow implementiert wird oder der HTTP-Interceptor für Bearer-Tokens konfiguriert werden soll.
disable-model-invocation: true
---

# Authentifizierung (JWT)

## Checkliste

```
- [ ] 1. Backend: Abhängigkeiten installieren
- [ ] 2. Backend: AuthService (Login, Token-Generierung)
- [ ] 3. Backend: auth-Middleware (Token verifizieren)
- [ ] 4. Backend: Login-Route anlegen
- [ ] 5. Backend: Geschützte Routen absichern
- [ ] 6. Frontend: AuthService
- [ ] 7. Frontend: HTTP-Interceptor
- [ ] 8. Frontend: Route Guard
- [ ] 9. Frontend: Login-Komponente
- [ ] 10. Tests schreiben
```

## Backend

### Schritt 1: Abhängigkeiten

```bash
npm install jsonwebtoken bcryptjs
npm install --save-dev @types/jsonwebtoken @types/bcryptjs
```

### Schritt 2: AuthService

`src/services/auth.service.ts`:
```typescript
import jwt from 'jsonwebtoken';
import bcrypt from 'bcryptjs';
import { prisma } from '../utils/prisma';

const JWT_SECRET = process.env.JWT_SECRET!;
const JWT_EXPIRES_IN = '8h';

export class AuthService {
  async login(email: string, password: string) {
    const user = await prisma.user.findUnique({ where: { email } });
    if (!user || !(await bcrypt.compare(password, user.passwordHash))) {
      throw new Error('Ungültige Zugangsdaten');
    }
    const token = jwt.sign({ userId: user.id, role: user.role }, JWT_SECRET, {
      expiresIn: JWT_EXPIRES_IN,
    });
    return { token, user: { id: user.id, email: user.email, role: user.role } };
  }
}
```

### Schritt 3: Auth-Middleware

`src/middleware/auth.middleware.ts`:
```typescript
import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';

export interface AuthRequest extends Request {
  user?: { userId: string; role: string };
}

export const requireAuth = (req: AuthRequest, res: Response, next: NextFunction) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'Nicht authentifiziert' });

  try {
    req.user = jwt.verify(token, process.env.JWT_SECRET!) as { userId: string; role: string };
    next();
  } catch {
    res.status(401).json({ error: 'Ungültiger Token' });
  }
};

export const requireRole = (role: string) =>
  (req: AuthRequest, res: Response, next: NextFunction) => {
    if (req.user?.role !== role) return res.status(403).json({ error: 'Keine Berechtigung' });
    next();
  };
```

### Schritt 4: Login-Route

`src/routes/auth.routes.ts`:
```typescript
import { Router } from 'express';
import { AuthController } from '../controllers/auth.controller';

const router = Router();
router.post('/login', AuthController.login);
export default router;
```

### Schritt 5: Routen absichern

```typescript
import { requireAuth } from '../middleware/auth.middleware';
router.get('/members', requireAuth, MemberController.findAll);
```

## Frontend

### Schritt 6: AuthService

`src/app/core/services/auth.service.ts`:
```typescript
import { Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { tap } from 'rxjs';
import { environment } from '../../../environments/environment';

@Injectable({ providedIn: 'root' })
export class AuthService {
  readonly currentUser = signal<{ id: string; email: string; role: string } | null>(null);

  constructor(private http: HttpClient) {
    const stored = localStorage.getItem('user');
    if (stored) this.currentUser.set(JSON.parse(stored));
  }

  login(email: string, password: string) {
    return this.http.post<{ token: string; user: object }>(
      `${environment.apiUrl}/auth/login`, { email, password }
    ).pipe(tap(({ token, user }) => {
      localStorage.setItem('token', token);
      localStorage.setItem('user', JSON.stringify(user));
      this.currentUser.set(user as any);
    }));
  }

  logout() {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    this.currentUser.set(null);
  }

  isLoggedIn() { return this.currentUser() !== null; }
}
```

### Schritt 7: HTTP-Interceptor

`src/app/core/interceptors/auth.interceptor.ts`:
```typescript
import { HttpInterceptorFn } from '@angular/common/http';

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const token = localStorage.getItem('token');
  if (!token) return next(req);
  return next(req.clone({ setHeaders: { Authorization: `Bearer ${token}` } }));
};
```

In `app.config.ts` registrieren:
```typescript
provideHttpClient(withInterceptors([authInterceptor]))
```

### Schritt 8: Route Guard

`src/app/core/guards/auth.guard.ts`:
```typescript
import { inject } from '@angular/core';
import { Router } from '@angular/router';
import { AuthService } from '../services/auth.service';

export const authGuard = () => {
  const auth = inject(AuthService);
  const router = inject(Router);
  return auth.isLoggedIn() ? true : router.createUrlTree(['/login']);
};
```

In Routen verwenden:
```typescript
{ path: 'members', canActivate: [authGuard], loadChildren: () => ... }
```

## .env ergänzen

```
JWT_SECRET=<sicherer-zufälliger-string-min-32-zeichen>
```

Generieren mit: `node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`
