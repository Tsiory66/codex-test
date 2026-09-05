# Manitra

Une expérience de rencontre mobile-first pensée pour Antananarivo : profils disponibles en direct, créneaux programmés, matching et conversations.

## Démarrer

```bash
npm install
cp .env.example .env.local
npm run dev
```

Renseignez les clés publiques de votre projet Supabase dans `.env.local`. L'interface reste explorable sans configuration ; connectez Supabase pour activer l'authentification et les requêtes.

## Base de données portable

Exécutez la migration unique `supabase/migrations/0001_init.sql` dans le SQL Editor Supabase, ou avec la CLI :

```bash
supabase db push
```

Elle contient le schéma, les communes de Tana, les index, le matching par trigger, la fonction RPC `discover_profiles`, et les politiques RLS. La découverte passe par le RPC afin que les champs publics utiles ne nécessitent jamais une politique de lecture globale sur `profiles`.

## Déploiement Vercel

Importez ce dépôt dans Vercel, ajoutez `VITE_SUPABASE_URL` et `VITE_SUPABASE_ANON_KEY` aux variables d'environnement, puis utilisez la commande de build `npm run build`.
