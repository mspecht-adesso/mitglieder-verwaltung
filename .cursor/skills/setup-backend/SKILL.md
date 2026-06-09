---
name: setup-backend
description: Erstellt das vollständige Backend-Gerüst für die Mitgliederverwaltung mit Node.js, TypeScript (strict), ExpressJS, Jest und ESLint. Verwenden wenn das Backend zum ersten Mal aufgesetzt wird, die Backend-Grundstruktur fehlt oder ein frisches Express-Projekt initialisiert werden soll.
disable-model-invocation: true
---

# Backend aufsetzen (Node.js + TypeScript + ExpressJS)

## Checkliste

```
- [ ] 1. package.json initialisieren
- [ ] 2. TypeScript + tsconfig konfigurieren
- [ ] 3. ExpressJS und Produktionsabhängigkeiten installieren
- [ ] 4. ESLint konfigurieren
- [ ] 5. Jest konfigurieren
- [ ] 6. Ordnerstruktur anlegen
- [ ] 7. Express-App-Grundgerüst erstellen
- [ ] 8. npm-Skripte einrichten
- [ ] 9. .gitignore und .env.example anlegen
- [ ] 10. Smoke-Test: Server startet ohne Fehler
```

## Schritt 1–2: package.json + TypeScript

```bash
cd backend
npm init -y
npm install --save-dev typescript @types/node ts-node-dev
npx tsc --init
```

`tsconfig.json` — Mindestanforderungen:
```json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "commonjs",
    "rootDir": "src",
    "outDir": "dist",
    "strict": true,
    "esModuleInterop": true,
    "resolveJsonModule": true,
    "baseUrl": ".",
    "paths": { "@/*": ["src/*"] }
  },
  "include": ["src"],
  "exclude": ["node_modules", "dist"]
}
```

## Schritt 3: Abhängigkeiten

```bash
# Produktion
npm install express zod cors helmet morgan

# Typen
npm install --save-dev @types/express @types/cors @types/morgan
```

## Schritt 4: ESLint

```bash
npm install --save-dev eslint @typescript-eslint/parser @typescript-eslint/eslint-plugin
```

`eslint.config.mjs`:
```js
import tseslint from '@typescript-eslint/eslint-plugin';
import tsparser from '@typescript-eslint/parser';

export default [
  { files: ['src/**/*.ts'], languageOptions: { parser: tsparser },
    plugins: { '@typescript-eslint': tseslint },
    rules: { ...tseslint.configs.recommended.rules, '@typescript-eslint/no-explicit-any': 'error' }
  }
];
```

## Schritt 5: Jest

```bash
npm install --save-dev jest ts-jest @types/jest
```

`jest.config.ts`:
```ts
export default {
  preset: 'ts-jest',
  testEnvironment: 'node',
  roots: ['<rootDir>/src'],
  collectCoverageFrom: ['src/**/*.ts', '!src/**/*.d.ts'],
  coverageThreshold: { global: { statements: 80, branches: 80, functions: 80, lines: 80 } },
};
```

## Schritt 6: Ordnerstruktur

```bash
mkdir -p src/{routes,controllers,services,middleware,models,utils}
```

## Schritt 7: Express-App-Grundgerüst

**`src/app.ts`** — App-Konfiguration (ohne listen):
```typescript
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import { errorHandler } from './middleware/error-handler';

const app = express();
app.use(helmet());
app.use(cors());
app.use(morgan('dev'));
app.use(express.json());

app.get('/health', (_req, res) => res.json({ status: 'ok' }));

app.use(errorHandler);
export default app;
```

**`src/server.ts`** — Einstiegspunkt:
```typescript
import app from './app';
const PORT = process.env.PORT ?? 3000;
app.listen(PORT, () => console.log(`Server läuft auf Port ${PORT}`));
```

**`src/middleware/error-handler.ts`**:
```typescript
import { Request, Response, NextFunction } from 'express';
export const errorHandler = (err: Error, _req: Request, res: Response, _next: NextFunction) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Interner Serverfehler' });
};
```

**`src/utils/logger.ts`**:
```typescript
export const logger = {
  info: (msg: string, meta?: object) => console.log(JSON.stringify({ level: 'info', msg, ...meta })),
  error: (msg: string, meta?: object) => console.error(JSON.stringify({ level: 'error', msg, ...meta })),
};
```

## Schritt 8: npm-Skripte

In `package.json`:
```json
{
  "scripts": {
    "dev": "ts-node-dev --respawn --transpile-only src/server.ts",
    "build": "tsc",
    "start": "node dist/server.js",
    "test": "jest",
    "test:coverage": "jest --coverage",
    "lint": "eslint ."
  }
}
```

## Schritt 9: .gitignore + .env.example

`.gitignore`: `node_modules/`, `dist/`, `.env`, `coverage/`

`.env.example`: `PORT=3000`, `NODE_ENV=development`, `DATABASE_URL=`

## Schritt 10: Smoke-Test

```bash
npm run dev
# Erwartet: "Server läuft auf Port 3000"
curl http://localhost:3000/health
# Erwartet: {"status":"ok"}
```
