# Aqar Manager Admin

Angular 22.3.4 dashboard · standalone components · signals · lazy routes · RTL toggle.

```bash
npm install
npm start          # http://localhost:4200
npm run build      # production build in dist/
```

- API URL and app name: `src/environments/environment.ts`
- Sidebar, tables and forms are generated from `src/app/config/resources.ts`. Add a resource there and it gets a list page, search, pagination and a create/edit form.
- Brand colors: CSS variables at the top of `src/styles.scss`.

This dashboard reads Supabase directly (`src/app/core/api.service.ts`, `src/app/core/supabase.ts`).
