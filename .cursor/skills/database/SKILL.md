---
name: database
description: Anbindung von PostgreSQL an das Express-Backend mit Prisma als ORM, Migrations-Workflow und Datenbanktest-Setup. Verwenden wenn die Datenbankanbindung eingerichtet werden soll, ein neues Datenbankmodell (Tabelle/Entity) angelegt wird, eine Migration erstellt oder ausgeführt werden soll, oder Datenbankabfragen implementiert werden.
disable-model-invocation: true
---

# Datenbank (PostgreSQL + Prisma)

## Checkliste Ersteinrichtung

```
- [ ] 1. Prisma installieren und initialisieren
- [ ] 2. DATABASE_URL in .env konfigurieren
- [ ] 3. Prisma Schema definieren
- [ ] 4. Erste Migration erstellen
- [ ] 5. Prisma Client generieren
- [ ] 6. Prisma Client in Services einbinden
- [ ] 7. Test-Datenbank konfigurieren
```

## Schritt 1–2: Prisma einrichten

```bash
cd backend
npm install prisma @prisma/client
npx prisma init
```

`.env`:
```
DATABASE_URL="postgresql://user:password@localhost:5432/mitgliederverwaltung?schema=public"
```

`.env.test`:
```
DATABASE_URL="postgresql://user:password@localhost:5432/mitgliederverwaltung_test?schema=public"
```

## Schritt 3: Schema definieren (`prisma/schema.prisma`)

```prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model Member {
  id          String   @id @default(cuid())
  firstName   String
  lastName    String
  email       String   @unique
  phone       String?
  memberSince DateTime @default(now())
  isActive    Boolean  @default(true)
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt
}
```

## Schritt 4–5: Migration und Client

```bash
# Migration erstellen und anwenden
npx prisma migrate dev --name init

# Client generieren (nach Schema-Änderungen)
npx prisma generate
```

## Schritt 6: Prisma Client als Singleton

`src/utils/prisma.ts`:
```typescript
import { PrismaClient } from '@prisma/client';

const globalForPrisma = globalThis as unknown as { prisma: PrismaClient };

export const prisma =
  globalForPrisma.prisma ??
  new PrismaClient({ log: process.env.NODE_ENV === 'development' ? ['query'] : [] });

if (process.env.NODE_ENV !== 'production') globalForPrisma.prisma = prisma;
```

In Services importieren:
```typescript
import { prisma } from '../utils/prisma';

export class MemberService {
  async findAll() {
    return prisma.member.findMany({ where: { isActive: true } });
  }

  async findById(id: string) {
    const member = await prisma.member.findUnique({ where: { id } });
    if (!member) throw new Error('Mitglied nicht gefunden');
    return member;
  }
}
```

## Neues Datenbankmodell anlegen

1. Modell in `prisma/schema.prisma` ergänzen
2. Migration erstellen: `npx prisma migrate dev --name <beschreibung>`
3. Client regenerieren: `npx prisma generate`
4. TypeScript-Interface in `src/models/` ableiten (kann aus Prisma-Typen generiert werden)
5. Service-Methoden implementieren + Tests schreiben

## Test-Setup (Jest mit Prisma)

`jest.config.ts` ergänzen:
```typescript
globalSetup: './src/utils/test-setup.ts',
globalTeardown: './src/utils/test-teardown.ts',
```

`src/utils/test-setup.ts`:
```typescript
import { execSync } from 'child_process';
export default async () => {
  process.env.DATABASE_URL = process.env.TEST_DATABASE_URL;
  execSync('npx prisma migrate deploy', { env: process.env });
};
```

## Nützliche Prisma-Befehle

| Befehl | Zweck |
|---|---|
| `npx prisma migrate dev` | Migration erstellen + anwenden (Dev) |
| `npx prisma migrate deploy` | Migration anwenden (Produktion) |
| `npx prisma migrate reset` | DB zurücksetzen + alle Migrations neu ausführen |
| `npx prisma studio` | Daten im Browser ansehen |
| `npx prisma generate` | Client nach Schema-Änderung neu generieren |
| `npx prisma db seed` | Seed-Daten einspielen |
