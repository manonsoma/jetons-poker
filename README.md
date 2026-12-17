# Jetons

Jetons de poker virtuels pour jouer entre amis : chacun ouvre le site sur son téléphone, rejoint la table par code ou QR code, et voit ses jetons, les mises et le pot en temps réel. Les vraies cartes restent sur la table.

- Texas Hold'em, blinds et tapis de départ réglables, pots annexes gérés automatiquement.
- L'appli est dans `app/` (`app/index.html`, installable : manifest + service worker). La racine `index.html` redirige vers `app/` en attendant le site vitrine.
- Une seule page (`app/index.html`), synchro via Supabase (table `poker_tables` + fonctions `poker_create` / `poker_save`, temps réel Postgres).
- Mode test hors-ligne : ajouter `?local=1` à l'URL (plusieurs onglets du même navigateur).

## Site vitrine

- `index.html` (racine) + `img/` : page de présentation (SEO, schema.org, FAQ), en ligne sur https://manonsoma.github.io/jetons-poker/ ; les anciens liens de table (`?t=…`, `?vue=…`, `?local=1`) sont renvoyés vers `app/`.
- `sitemap.xml`, `robots.txt`, `llms.txt` (résumé pour les assistants IA) à la racine.
